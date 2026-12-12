#!/bin/bash
# Comparator (leanprover/comparator v4.34.0) on the two configuration files shipped in openai/math.
export PATH=/u/mrubinst/oaierh/tools:$HOME/.elan/bin:$PATH
ulimit -n $(ulimit -Hn); ulimit -s unlimited 2>/dev/null || true
L=/u/mrubinst/oaierh; W=/tmp/mrubinst_oai/w; S=/tmp/mrubinst_oai/math/lean; cd $W
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
cp -n $S/ComparatorChallenges/ExtendedRiemannHypothesis.json $S/ComparatorChallenges/HeckeArtin.json ComparatorChallenges/
for c in ${@:-ExtendedRiemannHypothesis HeckeArtin}; do
  st "comparator $c begin (lake env comparator ComparatorChallenges/$c.json; sandbox: landrun)"
  /usr/bin/time -v lake env comparator ComparatorChallenges/$c.json > $L/comparator.$c.log 2> $L/comparator.$c.err; rc=$?
  if [ $rc -eq 0 ]; then st "comparator $c ok: $(tail -1 $L/comparator.$c.log | cut -c1-120)"; else st "comparator $c FAILED rc=$rc: $(grep -v "^\s" $L/comparator.$c.err | tail -1 | cut -c1-160)"; fi
done
st "comparator finished"
