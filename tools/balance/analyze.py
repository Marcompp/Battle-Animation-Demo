import json, statistics as st
from collections import defaultdict
R = json.load(open("results.json")); C = R["chars"]; keys = sorted(C); N = R["n_matrix"]
W = defaultdict(dict); first = defaultdict(lambda: [0, 0]); second = defaultdict(lambda: [0, 0])
for pk, (wf, ws) in R["matrix"].items():
    x, y = pk.split("|")
    W[x][y] = (wf + ws) / (2 * N); W[y][x] = 1 - W[x][y]  # no draws observed
    first[x][0] += wf; first[x][1] += N; second[x][0] += ws; second[x][1] += N
    first[y][0] += N - ws; first[y][1] += N; second[y][0] += N - wf; second[y][1] += N
ov = {k: st.mean(W[k].values()) for k in keys}
var = defaultdict(dict)
for k, lab, p in R["variants"]: var[k][lab] = p
out = {"overall": ov, "W": {k: dict(W[k]) for k in keys}, "first": {k: first[k][0]/first[k][1] for k in keys},
       "second": {k: second[k][0]/second[k][1] for k in keys}, "var": var, "chars": C, "avg_turns": R["avg_turns"], "n": N, "n_abl": R["n_abl"]}
# skills
sk = defaultdict(list)
fights_per_char = 2 * N * (len(keys) - 1)
for k in keys:
    for s, rate in C[k]["skills"].items():
        d = var[k]["base"] - var[k]["-" + s]
        procs = R["procs"].get(f"{k}|{s}", 0) / fights_per_char
        sk[s].append(dict(char=k, rate=rate, delta=d, procs=procs))
out["skills"] = sk
stats = {}
for lab in ["+1hp", "+1dmg", "+1df", "+5hit", "+5crt", "+5eva"]:
    stats[lab] = {k: var[k][lab] - var[k]["base"] for k in keys}
out["stats"] = stats
json.dump(out, open("analysis.json", "w"))
print("avg turns", round(R["avg_turns"], 1), "first-striker", round(st.mean(out["first"].values())*100, 1))
print("base-vs-matrix check (pp):", round(max(abs(var[k]["base"] - ov[k]) for k in keys)*100, 2))
print("sd", round(st.pstdev(ov.values())*100, 1))
print("\n== RANKING with best/worst ==")
for i, k in enumerate(sorted(keys, key=lambda k: -ov[k]), 1):
    o = sorted(W[k], key=lambda y: -W[k][y]); c = C[k]
    print(f"{i}|{k}|{c['name']}|{ov[k]*100:.1f}|{out['first'][k]*100:.0f}/{out['second'][k]*100:.0f}|"
          + ", ".join(f"{C[y]['name']} {W[k][y]*100:.0f}" for y in o[:2]) + "|" + ", ".join(f"{C[y]['name']} {W[k][y]*100:.0f}" for y in o[-2:][::-1]))
print("\n== SKILLS (delta = win% lost when removed) ==")
for s, L in sorted(sk.items(), key=lambda kv: -st.mean(x["delta"] for x in kv[1])):
    md = st.mean(x["delta"] for x in L) * 100; rates = [x["rate"] for x in L]
    per10 = st.mean(x["delta"] / x["rate"] * 10 for x in L if x["rate"] > 0) * 100 if any(x["rate"] for x in L) else float("nan")
    best = max(L, key=lambda x: x["delta"])
    print(f"{s}|{len(L)}|{min(rates)}-{max(rates)}|{md:+.1f}|{per10:+.2f}|{st.mean(x['procs'] for x in L):.2f}|{C[best['char']]['name']} {best['delta']*100:+.1f}")
print("\n== STAT VALUE (avg win% gain) ==")
for lab, d in stats.items():
    v = list(d.values()); bk = max(d, key=d.get); wk = min(d, key=d.get)
    print(f"{lab}|{st.mean(v)*100:+.2f}|{C[bk]['name']} {d[bk]*100:+.1f}|{C[wk]['name']} {d[wk]*100:+.1f}")
