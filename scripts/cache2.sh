#!/bin/bash
export PATH=$HOME/.elan/bin:$PATH
ulimit -n $(ulimit -Hn)
L=/u/mrubinst/oaierh; W=/tmp/mrubinst_oai/w; cd $W
st(){ echo "$(date -u +%FT%TZ) $(hostname -s) $*" >> $L/STAGES; }
st "cache_get retry (first attempt ran out of file descriptors while unpacking; limit raised to $(ulimit -n))"
mv $L/cache.log $L/cache.attempt1.log
lake exe cache get > $L/cache.log 2>&1 && st "cache_get ok" || { st "cache_get FAILED"; exit 1; }
python3 - <<"P" >> $L/STAGES
import json,time,socket
a = {p["name"]: p["rev"] for p in json.load(open("lake-manifest.json"))["packages"]}
b = {p["name"]: p["rev"] for p in json.load(open(".lake/packages/mathlib/lake-manifest.json"))["packages"]}
diff = [k for k in b if a.get(k) != b[k]]
print(time.strftime("%FT%TZ", time.gmtime()), socket.gethostname().split(".")[0], "manifest check: revisions of the Mathlib dependencies are", "equal to those in Mathlib own manifest" if not diff else "DIFFERENT from Mathlib own manifest: %s" % diff)
P
exec $L/build.sh
