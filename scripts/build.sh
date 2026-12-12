#!/bin/bash
# Build the 1,083 modules, print axioms, replay every module through the kernel.
export PATH=$HOME/.elan/bin:$PATH
ulimit -n $(ulimit -Hn); ulimit -s unlimited 2>/dev/null || true
L=/u/mrubinst/oaierh; W=/tmp/mrubinst_oai/w; cd $W
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
st "build begin modules=$(wc -l < $L/erh.modules) lean=$(lean --version | cut -d, -f1) mathlib=$(git -C .lake/packages/mathlib rev-parse --short HEAD)"
/usr/bin/time -v nice -n 5 lake build OAI ComparatorChallenges > $L/build.log 2> $L/build.time; rc=$?
if [ $rc -eq 0 ]; then st "build ok"; else st "build FAILED rc=$rc"; exit 1; fi
st "axioms begin"
cat > $L/OurAxioms.lean <<"A"
import OAI.NumberTheory.ExtendedRiemannHypothesis.FormalConjectures
import OAI.NumberTheory.ExtendedRiemannHypothesis.Main
open OAI.NumberTheory
#print axioms OAI.NumberTheory.ExtendedRiemannHypothesis.riemannHypothesis
#print axioms OAI.NumberTheory.GRH.generalized_riemann_hypothesis
#print axioms OAI.NumberTheory.ERH.extended_riemann_hypothesis
#print axioms OAI.NumberTheory.ExtendedRiemannHypothesis.dedekindZeta_criticalLine
#print axioms OAI.NumberTheory.ExtendedRiemannHypothesis.exists_heckeLFunction
#print axioms OAI.NumberTheory.ExtendedRiemannHypothesis.exists_artinLFunction
#check (OAI.NumberTheory.ExtendedRiemannHypothesis.riemannHypothesis : RiemannHypothesis)
#check @OAI.NumberTheory.GRH.generalized_riemann_hypothesis
#check @OAI.NumberTheory.ERH.extended_riemann_hypothesis
#print OAI.NumberTheory.ERH.ExtendedRiemannHypothesis
#print OAI.NumberTheory.ERH.IsDedekindZeta
#print RiemannHypothesis
#check @OAI.NumberTheory.ExtendedRiemannHypothesis.dedekindZeta_criticalLine
A
lake env lean $L/OurAxioms.lean > $L/our_axioms.out 2>&1 && st "axioms ok" || st "axioms FAILED"
st "replay begin (leanchecker on each module)"
mkdir -p $L/replay /tmp/mrubinst_oai/rp; : > $L/replay/ok; : > $L/replay/bad
cat $L/erh.modules | xargs -P 40 -I{} bash -c "if lake env leanchecker {} > /tmp/mrubinst_oai/rp/{}.log 2>&1; then echo {} >> $L/replay/ok; else echo {} >> $L/replay/bad; cp /tmp/mrubinst_oai/rp/{}.log $L/replay/; fi; rm -f /tmp/mrubinst_oai/rp/{}.log"
st "replay done ok=$(wc -l < $L/replay/ok) bad=$(wc -l < $L/replay/bad)"
st "pipeline finished"
