#!/bin/bash
# Fetch openai/math at the commit under test, on local disk; install the pinned toolchain.
export PATH=$HOME/.elan/bin:$PATH
L=/u/mrubinst/oaierh; T=/tmp/mrubinst_oai
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
cd $T
st "fetch begin (git clone --depth 1 https://github.com/openai/math, main)"
if [ ! -d math/.git ]; then git clone --depth 1 https://github.com/openai/math.git math > $L/clone.log 2>&1 || { st "clone FAILED"; exit 1; }; fi
cd math
st "fetch ok commit=$(git rev-parse HEAD) date=$(git log -1 --format=%cI) lean_files=$(find lean -name "*.lean" | wc -l) size=$(du -sh . | cut -f1)"
git rev-parse HEAD > $L/commit.txt
cp lean/lean-toolchain lean/lake-manifest.json lean/lakefile.lean $L/
TC=$(tr -d "[:space:]" < lean/lean-toolchain)
st "toolchain $TC install begin"
elan toolchain install "$TC" > $L/elan.log 2>&1; st "toolchain rc=$? bin: $(ls $HOME/.elan/toolchains/$(echo $TC | sed "s|/|--|; s|:|---|")/bin | tr "\n" " ")"
st "fetch finished"
