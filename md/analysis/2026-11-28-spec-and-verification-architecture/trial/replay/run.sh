#!/bin/sh
# Replays the Quint model of the timeline against Stratta.Timeline with quint_connect.
# No Mix and no Hex: every dependency is compiled from a git checkout with elixirc.
#
#   run.sh STRATTA CHECKOUTS MODEL
#
# STRATTA   a checkout of stratta
# CHECKOUTS a folder holding git checkouts named jason and quint-connect-elixir
# MODEL     the .qnt file to replay: ../model/timeline.qnt, or timeline_rules.qnt, which
#           ../model/variants.py writes and which the code is expected to fail
# Set TRACES to a folder of recorded traces (*.itf.json) to replay those and not run quint;
# SAMPLES, STEPS and SEED set how many traces quint writes, how long, and from which seed.
# Needs elixir (1.19 or later, as quint_connect asks) and quint on PATH.
set -e
here=$(cd "$(dirname "$0")" && pwd)
stratta=$1; deps=$2; model=$3
out=${TRIAL_OUT:-/tmp/stratta-quint-trial}; mkdir -p "$out/jason" "$out/qc" "$out/stub" "$out/tl" "$out/driver"
[ -f "$out/jason/Elixir.Jason.beam" ] || elixirc -o "$out/jason" $(find "$deps/jason/lib" -name '*.ex')
# quint_connect.ex only holds the package's version, which it reads from Mix; nothing else uses it.
[ -f "$out/qc/Elixir.QuintConnect.Replay.beam" ] || elixirc -pa "$out/jason" -o "$out/qc" $(find "$deps/quint-connect-elixir/lib/quint_connect" -name '*.ex')
elixirc -o "$out/stub" "$stratta/md/analysis/2026-11-27-verification-design/spike/event_stub.ex"
PA="-pa $out/jason -pa $out/qc -pa $out/stub"
elixirc $PA -o "$out/tl" "$stratta/core/lib/stratta/timeline.ex"
elixirc $PA -pa "$out/tl" -o "$out/driver" "$here/timeline_driver.ex"
TIMELINE_QNT=$model elixir $PA -pa "$out/tl" -pa "$out/driver" -r "$here/helper.exs" "$here/timeline_mbt_test.exs"
