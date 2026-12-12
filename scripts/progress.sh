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
echo "--- axioms"; cat $L/our_axioms.out 2>/dev/null | head -60
echo "--- stages"; cat $L/STAGES
