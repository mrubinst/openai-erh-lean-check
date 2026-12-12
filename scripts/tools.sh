#!/bin/bash
# Build the checking tools with the pinned toolchain (v4.34.1): lean4export, comparator, landrun.
export PATH=$HOME/.elan/bin:$PATH
L=/u/mrubinst/oaierh; TT=/tmp/mrubinst_oai/tools; mkdir -p $TT $L/tools; cd $TT
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
st "tools begin"
[ -d comparator ] || git clone -q https://github.com/leanprover/comparator.git
( cd comparator && git checkout -q v4.34.0 && echo "leanprover/lean4:v4.34.1" > lean-toolchain && lake build > $L/tools/comparator.build.log 2>&1 ); rc=$?
st "comparator v4.34.0 ($(cd comparator && git rev-parse --short HEAD)) built with v4.34.1 rc=$rc"
[ -d lean4export ] || git clone -q https://github.com/leanprover/lean4export.git
( cd lean4export && git checkout -q 076e8e57707e813375e8f9da8bf989799ace9680 && echo "leanprover/lean4:v4.34.1" > lean-toolchain && lake build > $L/tools/lean4export.build.log 2>&1 ); rc=$?
st "lean4export 076e8e57 (the commit comparator v4.34.0 pins) built with v4.34.1 rc=$rc"
[ -d landrun ] || git clone -q https://github.com/Zouuup/landrun.git
( cd landrun && go build -o landrun ./cmd/landrun > $L/tools/landrun.build.log 2>&1 ); rc=$?
st "landrun ($(cd landrun && git rev-parse --short HEAD)) go build rc=$rc"
cp -f comparator/.lake/build/bin/comparator lean4export/.lake/build/bin/lean4export landrun/landrun $L/tools/ 2>> $L/tools/copy.err
ls -la $L/tools > $L/tools/ls.txt
st "tools finished: $(ls $L/tools | grep -v -E "log|txt|err" | tr "\n" " ")"
