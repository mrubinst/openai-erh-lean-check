#!/bin/bash
# lean4lean at the commit that targets Lean v4.34 (0048ed71), built with v4.34.1.
export PATH=$HOME/.elan/bin:$PATH; ulimit -n $(ulimit -Hn); ulimit -s unlimited 2>/dev/null || true
L=/u/mrubinst/oaierh; st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
cd /tmp/mrubinst_oai/tools/lean4lean && git checkout -q 0048ed71e784ecb5344de3c056cc415e8564f016 && echo leanprover/lean4:v4.34.1 > lean-toolchain
st "lean4lean 0048ed71 (targets Lean v4.34.0) build begin with v4.34.1"
lake build lean4lean > $L/tools/lean4lean34.build.log 2>&1; rc=$?
st "lean4lean 0048ed71 build rc=$rc"
