#!/bin/bash
L=/u/mrubinst/oaierh; W=/tmp/mrubinst_oai/w
echo "commit=$(cat $L/commit.txt 2>/dev/null)"
echo "total=$(wc -l < $L/erh.modules)"
echo "built=$(find $W/.lake/build/lib -name "*.olean" 2>/dev/null | wc -l)"
echo "build_errors=$(grep -c "^error" $L/build.log 2>/dev/null)"
echo "replay_ok=$(cat $L/replay/ok 2>/dev/null | wc -l)"
echo "replay_bad=$(cat $L/replay/bad 2>/dev/null | wc -l)"
echo "load=$(cut -d" " -f1 /proc/loadavg)"
echo "now=$(date -u +"%Y-%m-%d %H:%M UTC")"
for f in $L/kv/*; do [ -f "$f" ] && echo "$(basename $f)=$(head -1 $f)"; done
# kernels on the export, comparator
for k in lean paranoid lean4lean lean4lean34 nanoda conleche conron; do
  s=$(cat /u/mrubinst/oaierh/kernels/$k.status 2>/dev/null); set -- $s
  case "$1" in ok) v="passed ($2 s)";; FAIL) v="FAILED (exit code $2, after $3 s)";; running) v="running";; *) v="not started";; esac
  echo "k_$k=$v"
done
for c in ExtendedRiemannHypothesis HeckeArtin; do
  l=$(grep "comparator $c " /u/mrubinst/oaierh/STAGES | tail -1)
  case "$l" in *" ok"*) v="passed";; *FAILED*) v="FAILED";; *begin*) v="running since $(echo "$l" | cut -c12-16) UTC";; *) v="not started";; esac
  echo "cmp_$c=$v"
done
echo "--- axioms"; cat $L/our_axioms.out 2>/dev/null | head -60
echo "--- stages"; cat $L/STAGES
