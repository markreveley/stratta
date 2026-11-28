#!/usr/bin/env python3
"""Writes the variants of timeline.qnt that the trial used, beside it.

    variants.py [--tla]

timeline_rules.qnt   the same model with asCode = false: what the fourteen rules ask for.
timeline_tla.qnt     the model with one more variable, picked, holding what the last step
                     chose, for a connector that reads the step from the state.
timeline_tla_rules.qnt   both changes.

With --tla, and quint on PATH, it also compiles the last two to TLA+ and adds the names
tla_connect expects: Timeline.tla and TimelineRules.tla.
"""
import os, re, subprocess, sys, tempfile

here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, "timeline.qnt"), encoding="utf-8").read()

def rules(text, module):
    return text.replace("pure val asCode = true", "pure val asCode = false").replace("module timeline {", "module %s {" % module, 1)

PICKS = {
    "init": "noPick", "UserMsg": "noPick", "ToolCall": "noPick", "ApprovalReq": "noPick", "Notice": "noPick", "Restart": "noPick",
    "Delta": 'noPick.with("kind", kind).with("chunk", chunk)',
    "Final": 'noPick.with("chunk", chunk)',
    "ToolResult": 'noPick.with("k", k).with("status", status)',
    "Answer": 'noPick.with("k", k).with("decision", decision)',
    "TurnEnd": 'noPick.with("how", how)',
}

def with_picks(text):
    text = text.replace(
        "  var ended: List[int]\n",
        "  var ended: List[int]\n"
        "  // For connectors that read the step from the state: what the last step picked.\n"
        "  var picked: { kind: str, chunk: int, k: int, status: str, decision: str, how: str }\n\n"
        '  pure val noPick = { kind: "", chunk: 0, k: 0, status: "", decision: "", how: "" }\n', 1)
    return re.sub(r"^(\s*)last' = \"(\w+)\",$",
                  lambda m: m.group(0) + "\n" + m.group(1) + "picked' = " + PICKS[m.group(2)] + ",", text, flags=re.M)

ADDED = '''
(* Added by hand for tla_connect, which calls Apalache with its default names and
   asks for traces as counterexamples to an invariant. *)
Init == q_init
Next == q_step

(* "No thread ever holds six items": each counterexample is a trace that reaches six. *)
(*
  @type: (() => Bool);
*)
TraceShort == Len(items) < 6

(* Two traces count as different when their last step or their items differ. *)
(*
  @type: (() => <<Str, Int>>);
*)
TraceView == <<last, Len(items)>>

================================================================================
'''

def write(name, text):
    open(os.path.join(here, name), "w", encoding="utf-8").write(text)
    print("wrote", name)

write("timeline_rules.qnt", rules(src, "timeline_rules"))
tla = with_picks(src).replace("module timeline {", "module timeline_tla {", 1)
write("timeline_tla.qnt", tla)
write("timeline_tla_rules.qnt", rules(tla.replace("module timeline_tla {", "module timeline {", 1), "timeline_tla_rules"))

if "--tla" in sys.argv:
    for qnt, module, out in (("timeline_tla.qnt", "timeline_tla", "Timeline"), ("timeline_tla_rules.qnt", "timeline_tla_rules", "TimelineRules")):
        r = subprocess.run(["quint", "compile", "--target", "tlaplus", os.path.join(here, qnt)], capture_output=True, text=True, check=True, cwd=tempfile.gettempdir())
        body = r.stdout[r.stdout.index("-----"):]
        body = body[: body.rindex("\n", 0, body.rindex("====="))].replace("MODULE " + module, "MODULE " + out)
        write(out + ".tla", body + ADDED)
