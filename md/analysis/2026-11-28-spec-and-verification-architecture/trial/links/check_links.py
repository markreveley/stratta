#!/usr/bin/env python3
"""Checks that what each OpenSpec requirement names exists.

Under a requirement's sentence, a line may name what holds it:

    - Model: `path/to/model.qnt` `ruleName`
    - Twin: `Lean.declaration_name`
    - Test: `path/to/test_file` "name of the test"

For each line this script checks that the model file defines the rule, that Lean knows the
declaration and that its proof rests only on Lean's three standard axioms, and that the
test file holds a test of that name. It also lists requirements that name nothing.

    check_links.py REPO [--specs DIR] [--lean DIR --import MODULE]

REPO is the folder that paths on Model and Test lines are read from. The specs are
REPO/openspec/specs unless --specs names another folder.

Exit 0 when every name resolves, 1 when one does not, 2 when it could not run.
"""
import argparse, os, re, subprocess, sys, tempfile

STANDARD = {"propext", "Classical.choice", "Quot.sound"}

def requirements(spec_path):
    name, out = None, []
    for line in open(spec_path, encoding="utf-8").read().split("\n"):
        m = re.match(r"^### Requirement:\s*(.+?)\s*$", line)
        if m:
            name = m.group(1); out.append((name, [])); continue
        if line.startswith("## ") and not line.startswith("### "):
            name = None
        if name is None:
            continue
        m = re.match(r"^- (Model|Twin|Test):\s*(.*)$", line)
        if m:
            out[-1][1].append((m.group(1), m.group(2)))
    return out

def check_model(repo, rest):
    m = re.match(r"^`([^`]+)`\s+`([^`]+)`\s*$", rest)
    if not m:
        return "malformed line"
    path, rule = os.path.join(repo, m.group(1)), m.group(2)
    if not os.path.isfile(path):
        return f"no file {m.group(1)}"
    if not re.search(rf"^\s*(pure\s+)?(val|def|temporal)\s+{re.escape(rule)}\b", open(path, encoding="utf-8").read(), re.M):
        return f"{m.group(1)} defines no rule named {rule}"
    return None

def check_test(repo, rest):
    m = re.match(r'^`([^`]+)`\s+"(.+)"\s*$', rest)
    if not m:
        return "malformed line"
    path, name = os.path.join(repo, m.group(1)), m.group(2)
    if not os.path.isfile(path):
        return f"no file {m.group(1)}"
    if f'"{name}"' not in open(path, encoding="utf-8").read():
        return f"{m.group(1)} holds no test named \"{name}\""
    return None

def check_twin(lean_dir, module, rest):
    m = re.match(r"^`([^`]+)`\s*$", rest)
    if not m:
        return "malformed line", None
    decl = m.group(1)
    if not lean_dir:
        return "no Lean project given (--lean)", None
    with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=lean_dir, delete=False) as f:
        f.write(f"import {module}\n#check @{decl}\n#print axioms {decl}\n")
        tmp = f.name
    try:
        r = subprocess.run(["lake", "env", "lean", os.path.basename(tmp)], cwd=lean_dir, capture_output=True, text=True)
    finally:
        os.unlink(tmp)
    text = r.stdout + r.stderr
    if r.returncode != 0:
        first = next((l for l in text.split("\n") if "error" in l), text.strip().split("\n")[0] if text.strip() else "lean failed")
        return f"Lean does not know {decl}: {first.split('error:')[-1].strip()}", None
    m = re.search(r"depends on axioms: \[(.*?)\]", text, re.S)
    axioms = set(a.strip() for a in m.group(1).split(",")) if m else set()
    extra = axioms - STANDARD
    if extra:
        return f"{decl} rests on {', '.join(sorted(extra))}", axioms
    return None, axioms

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("repo"); ap.add_argument("--specs"); ap.add_argument("--lean"); ap.add_argument("--import", dest="module")
    a = ap.parse_args()
    specs = a.specs or os.path.join(a.repo, "openspec", "specs")
    if not os.path.isdir(specs):
        print(f"no {specs}", file=sys.stderr); return 2
    bad = 0
    for cap in sorted(os.listdir(specs)):
        path = os.path.join(specs, cap, "spec.md")
        if not os.path.isfile(path):
            continue
        for name, links in requirements(path):
            print(f"{cap}: {name}")
            if not links:
                print("    names nothing")
            for kind, rest in links:
                if kind == "Model":
                    err, note = check_model(a.repo, rest), ""
                elif kind == "Test":
                    err, note = check_test(a.repo, rest), ""
                else:
                    err, axioms = check_twin(a.lean, a.module, rest)
                    note = "" if err or axioms is None else (f"  (axioms: {', '.join(sorted(axioms))})" if axioms else "  (no axioms)")
                print(f"    {'FAIL' if err else 'ok  '} {kind}: {rest}{note}" + (f"\n         {err}" if err else ""))
                bad += 1 if err else 0
    print(f"\n{bad} name(s) did not resolve" if bad else "\nevery name resolves")
    return 1 if bad else 0

sys.exit(main())
