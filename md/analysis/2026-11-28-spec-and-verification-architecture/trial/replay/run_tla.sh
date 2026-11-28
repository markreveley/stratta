#!/bin/sh
# Replays traces that Apalache writes from the TLA+ form of the model against Stratta.Timeline
# with tla_connect. No Mix and no Hex. tla_connect's client for Apalache's server needs the
# Req package, which is not compiled here; nothing below uses it.
#
#   run_tla.sh STRATTA CHECKOUTS TLA_SPEC APALACHE_BIN
#
# CHECKOUTS holds git checkouts named jason, quint-connect-elixir and tla-connect-elixir.
# TLA_SPEC is Timeline.tla or TimelineRules.tla, which ../model/variants.py --tla writes.
# APALACHE_BIN is apalache-mc; quint keeps one under ~/.quint/apalache-dist-*/apalache/bin.
set -e
here=$(cd "$(dirname "$0")" && pwd)
stratta=$1; deps=$2; spec=$3; apalache=$4
out=${TRIAL_OUT:-/tmp/stratta-quint-trial}; mkdir -p "$out/jason" "$out/qc" "$out/tc" "$out/stub" "$out/tl" "$out/driver" "$out/tladriver"
[ -f "$out/jason/Elixir.Jason.beam" ] || elixirc -o "$out/jason" $(find "$deps/jason/lib" -name '*.ex')
[ -f "$out/qc/Elixir.QuintConnect.Replay.beam" ] || elixirc -pa "$out/jason" -o "$out/qc" $(find "$deps/quint-connect-elixir/lib/quint_connect" -name '*.ex')
[ -f "$out/tc/Elixir.TlaConnect.Replay.beam" ] || elixirc -pa "$out/jason" -o "$out/tc" $(find "$deps/tla-connect-elixir/lib" -name '*.ex' | grep -v -e rpc/client.ex -e interactive.ex -e '/tla_connect.ex$')
elixirc -o "$out/stub" "$stratta/md/analysis/2026-11-27-verification-design/spike/event_stub.ex"
PA="-pa $out/jason -pa $out/qc -pa $out/tc -pa $out/stub"
elixirc $PA -o "$out/tl" "$stratta/core/lib/stratta/timeline.ex"
elixirc $PA -pa "$out/tl" -o "$out/driver" "$here/timeline_driver.ex"
elixirc $PA -pa "$out/tl" -pa "$out/driver" -o "$out/tladriver" "$here/tla_driver.ex"
cd "$(dirname "$spec")"
TLA_SPEC=$(basename "$spec") APALACHE=$apalache elixir $PA -pa "$out/tl" -pa "$out/driver" -pa "$out/tladriver" "$here/tla_run.exs"
