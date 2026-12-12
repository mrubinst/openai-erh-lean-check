#!/usr/bin/env python3
# Import closure of given root modules inside the lean/ directory of openai/math.
# usage: closure.py <lean_dir> <out_prefix> Root.Module ...
import sys, os, re
lean, out, roots = sys.argv[1], sys.argv[2], sys.argv[3:]
IMP = re.compile(r"^\s*(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?([^\s]+)")
def path(m): return os.path.join(lean, *m.split(".")) + ".lean"
def imports(p):
    res = []; incomment = 0
    for line in open(p, encoding="utf-8", errors="replace"):
        s = line.strip()
        if incomment:
            if "-/" in s: incomment = 0
            continue
        if s.startswith("/-"):
            if "-/" not in s: incomment = 1
            continue
        if not s or s.startswith("--") or s == "module" or s.startswith("prelude"): continue
        m = IMP.match(line)
        if m: res.append(m.group(1)); continue
        break
    return res
seen, ext, order, edges = set(), {}, [], {}
stack = list(roots)
while stack:
    m = stack.pop()
    if m in seen: continue
    p = path(m)
    if not os.path.exists(p):
        ext[m] = ext.get(m, 0) + 1; continue
    seen.add(m); order.append(m)
    edges[m] = imports(p)
    stack.extend(edges[m])
loc = sum(sum(1 for _ in open(path(m), errors="replace")) for m in seen)
byt = sum(os.path.getsize(path(m)) for m in seen)
with open(out + ".modules", "w") as f: f.write("\n".join(sorted(seen)) + "\n")
with open(out + ".external", "w") as f: f.write("\n".join(sorted(ext)) + "\n")
with open(out + ".edges", "w") as f:
    for m in sorted(edges): f.write(m + "\t" + " ".join(edges[m]) + "\n")
# longest chain
import functools
sys.setrecursionlimit(1000000)
depth = {}
def d(m):
    st = [(m, 0)]
    while st:
        x, i = st[-1]
        ch = [c for c in edges.get(x, []) if c in seen]
        if i < len(ch):
            st[-1] = (x, i + 1)
            if ch[i] not in depth: st.append((ch[i], 0))
        else:
            depth[x] = 1 + max([depth[c] for c in ch], default=0); st.pop()
    return depth[m]
print("roots", " ".join(roots))
print("modules", len(seen), "lines", loc, "bytes", byt, "longest_chain", max(d(r) for r in roots if r in seen))
top = {}
for m in seen: k = ".".join(m.split(".")[:3]); top[k] = top.get(k, 0) + 1
for k in sorted(top, key=lambda k: -top[k])[:40]: print("  ", top[k], k)
pk = {}
for m in ext: k = m.split(".")[0]; pk[k] = pk.get(k, 0) + 1
print("external roots:", ", ".join(f"{k}({v})" for k, v in sorted(pk.items())))
