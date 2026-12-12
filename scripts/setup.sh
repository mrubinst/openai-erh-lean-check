#!/bin/bash
# Workspace with exactly the import closure of the ERH theorems (files copied unchanged from the
# clone), the pinned toolchain, and Mathlib at the commit pinned by the project manifest.
export PATH=$HOME/.elan/bin:$PATH
L=/u/mrubinst/oaierh; T=/tmp/mrubinst_oai; S=$T/math/lean; W=$T/w
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
mkdir -p $W && cd $W
while read m; do f=$(echo $m | tr . /).lean; mkdir -p $(dirname $f); cp -p $S/$f $f; done < $L/erh.modules
cp $S/lean-toolchain .
( cd $S && sha256sum $(sed "s|\.|/|g; s|$|.lean|" $L/erh.modules) ) > $L/SHA256SUMS.sources
( cd $W && sha256sum -c $L/SHA256SUMS.sources --quiet ) && st "workspace: $(wc -l < $L/erh.modules) source files copied, sha256 equal to the clone"
cat > lakefile.lean <<"K"
import Lake
open Lake DSL

-- Reduced configuration used for the independent check: same package name, toolchain and
-- options as lean/lakefile.lean of openai/math; the only dependency kept is Mathlib, because
-- the modules checked here import nothing else.
package OAI where
  version := v!"0.1.0"
  fixedToolchain := true
  leanOptions := #[⟨`autoImplicit, false⟩]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "d13f23b723b8a846827a245b89c10fc7d3f11612"

lean_lib OAI where globs := #[`OAI.+]
lean_lib ComparatorChallenges where globs := #[`ComparatorChallenges.+]
K
python3 - $S/lake-manifest.json <<"P"
import json, sys
m = json.load(open(sys.argv[1]))
keep = ["mathlib","plausible","LeanSearchClient","importGraph","proofwidgets","aesop","Qq","batteries","Cli"]
pk = [p for p in m["packages"] if p["name"] in keep]
assert len(pk) == len(keep), [p["name"] for p in pk]
m["packages"] = pk
json.dump(m, open("lake-manifest.json","w"), indent=1)
for p in pk: print(p["name"], p["rev"], "inherited" if p["inherited"] else "direct")
P
st "manifest: Mathlib and its 8 dependencies, revisions taken from the project manifest"
st "cache_get begin"
lake exe cache get > $L/cache.log 2>&1 && st "cache_get ok" || { st "cache_get FAILED"; exit 1; }
# compare with Mathlib own manifest
python3 - <<"P" >> $L/STAGES
import json,time,socket
a = {p["name"]: p["rev"] for p in json.load(open("lake-manifest.json"))["packages"]}
b = {p["name"]: p["rev"] for p in json.load(open(".lake/packages/mathlib/lake-manifest.json"))["packages"]}
diff = [k for k in b if a.get(k) != b[k]]
print(time.strftime("%FT%TZ", time.gmtime()), socket.gethostname().split(".")[0], "manifest check: revisions of Mathlib dependencies", "EQUAL to Mathlib own manifest" if not diff else "DIFFER: %s" % diff)
P
st "setup finished"
