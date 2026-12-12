#!/bin/bash
# lean4lean (commit 0048ed71, built with Lean v4.34.1) replaying, into a fresh environment, every constant
# of the module that states RH/GRH/ERH and of everything it imports (reads the compiled .olean files).
export PATH=$HOME/.elan/bin:$PATH; ulimit -n $(ulimit -Hn); ulimit -s unlimited 2>/dev/null || true
L=/u/mrubinst/oaierh; K=$L/kernels; W=/tmp/mrubinst_oai/w; cd $W
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
M=OAI.NumberTheory.ExtendedRiemannHypothesis.FormalConjectures
st "kernel lean4lean34 begin (lean4lean --fresh $M)"; echo running > $K/lean4lean34.status; t0=$(date +%s)
/usr/bin/time -v lake env /tmp/mrubinst_oai/tools/lean4lean/.lake/build/bin/lean4lean --fresh $M > $K/lean4lean34.log 2> $K/lean4lean34.time; rc=$?; dt=$(( $(date +%s) - t0 ))
if [ $rc -eq 0 ]; then echo "ok $dt" > $K/lean4lean34.status; st "kernel lean4lean34 ok ${dt}s: $(tail -1 $K/lean4lean34.log | cut -c1-120)"
else echo "FAIL $rc $dt" > $K/lean4lean34.status; st "kernel lean4lean34 FAILED rc=$rc ${dt}s: $(grep -v "^\s" $K/lean4lean34.time | tail -1 | cut -c1-160)"; fi
