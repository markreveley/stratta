#!/bin/sh
# Seeds one-change bugs into Stratta.Timeline with the spike's mutate.py and asks three
# detectors about each: the existing tests, the spike's generated tests, and the replay
# of recorded Quint traces through quint_connect.
#
#   mutants.sh STRATTA CHECKOUTS MODEL TRACES > results.tsv
#
# TRACES is a folder of recorded traces. The trial's 500 were written by
#   quint run model/timeline.qnt --backend typescript --mbt --max-samples 250 --n-traces 250 \
#     --max-steps 30 --seed 0x1 --out-itf 'TRACES/all_{seq}.itf.json'
#   quint run model/timeline.qnt --backend typescript --mbt --step stepInTurns --max-samples 250 \
#     --n-traces 250 --max-steps 30 --seed 0x2 --out-itf 'TRACES/turns_{seq}.itf.json'
#
# CHECKOUTS holds git checkouts named jason, stream_data and quint-connect-elixir.
set -e
here=$(cd "$(dirname "$0")" && pwd)
stratta=$1; deps=$2; model=$3; traces=$4
spike=$stratta/md/analysis/2026-11-27-verification-design/spike
out=${TRIAL_OUT:-/tmp/stratta-quint-trial}; mkdir -p "$out/sd" "$out/jason" "$out/qc" "$out/stub" "$out/driver"
[ -f "$out/sd/Elixir.StreamData.beam" ] || elixirc -o "$out/sd" $(find "$deps/stream_data/lib" -name '*.ex') >/dev/null 2>&1
[ -f "$out/jason/Elixir.Jason.beam" ] || elixirc -o "$out/jason" $(find "$deps/jason/lib" -name '*.ex') >/dev/null 2>&1
[ -f "$out/qc/Elixir.QuintConnect.Replay.beam" ] || elixirc -pa "$out/jason" -o "$out/qc" $(find "$deps/quint-connect-elixir/lib/quint_connect" -name '*.ex') >/dev/null 2>&1
elixirc -o "$out/stub" "$spike/event_stub.ex"
PA="-pa $out/sd -pa $out/jason -pa $out/qc -pa $out/stub"
python3 "$spike/mutate.py" "$stratta/core/lib/stratta/timeline.ex" "$out/mutants" >&2
printf 'id\tcompiles\texisting tests\tspike properties\tquint replay\n'
for d in "$out"/mutants/m*; do
  id=$(basename "$d"); rm -rf "$d/ebin" "$d/drv"; mkdir -p "$d/ebin" "$d/drv"
  if ! elixirc $PA -o "$d/ebin" "$d/timeline.ex" >"$d/compile.log" 2>&1; then printf '%s\tno\t-\t-\t-\n' "$id"; continue; fi
  if (cd "$stratta" && elixir $PA -pa "$d/ebin" -r "$spike/helper.exs" core/test/timeline_test.exs) >"$d/existing.log" 2>&1; then e=survived; else e=killed; fi
  if (cd "$stratta" && GREEN_ONLY=1 RUNS=200 elixir $PA -pa "$d/ebin" -r "$spike/helper.exs" "$spike/timeline_props_test.exs") >"$d/props.log" 2>&1; then p=survived; else p=killed; fi
  if elixirc $PA -pa "$d/ebin" -o "$d/drv" "$here/timeline_driver.ex" >"$d/driver.log" 2>&1 &&
     TRACES=$traces TIMELINE_QNT=$model elixir $PA -pa "$d/ebin" -pa "$d/drv" -r "$here/helper.exs" "$here/timeline_mbt_test.exs" >"$d/replay.log" 2>&1; then q=survived; else q=killed; fi
  printf '%s\tyes\t%s\t%s\t%s\n' "$id" "$e" "$p" "$q"
done
