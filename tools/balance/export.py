import json, os, statistics as st
A = json.load(open("analysis.json")); C = A["chars"]; W = A["W"]; ov = A["overall"]
Dr = A.get("D", {}); drawn = A.get("drawn", {})  # share of fights drawn; win % counts a draw as half
keys = sorted(C, key=lambda k: -ov[k])
meta = [{"label": "sim.py", "value": open("sim.py").read(), "type": "code", "lang": "python"},
        {"label": "analyze.py", "value": open("analyze.py").read(), "type": "code", "lang": "python"},
        {"label": "export.py", "value": open("export.py").read(), "type": "code", "lang": "python"},
        {"label": "Input", "value": f"scripts/battle/roster.gd + scenes.gd ({len(C)} characters), combat rules re-implemented from _turn / _astra / exchange / _roll / _hit_chance"}]
os.makedirs("out", exist_ok=True)
def dump(name, rows): json.dump({"rows": rows, "meta": meta}, open(f"out/{name}.json", "w"))
pct = lambda x: round(x * 100, 1)
rank = []
for i, k in enumerate(keys, 1):
    c = C[k]; o = sorted(W[k], key=lambda y: -W[k][y])
    rank.append({"rank": i, "class": k, "name": c["name"], "win_pct": pct(ov[k]), "draw_pct": pct(drawn.get(k, 0)), "first_pct": pct(A["first"][k]), "second_pct": pct(A["second"][k]),
                 "hp": c["hp"], "dmg": c["dmg"], "hit": c["hit"], "crt": c["crt"], "def": c["df"], "eva": c["eva"],
                 "skills": ", ".join(f"{s} {v}%" if v else s for s, v in c["skills"].items()),
                 "best": C[o[0]]["name"], "best_pct": pct(W[k][o[0]]), "worst": C[o[-1]]["name"], "worst_pct": pct(W[k][o[-1]])})
dump("ranking", rank)
dump("matchups", [{"name": C[k]["name"], "opponent": C[y]["name"], "win_pct": pct(W[k][y]), "draw_pct": pct(Dr.get(k, {}).get(y, 0))} for k in keys for y in keys if y != k])
sk = []
for s, L in A["skills"].items():
    rated = [x for x in L if x["rate"] > 0]
    best = max(L, key=lambda x: x["delta"])
    sk.append({"skill": s, "holders": len(L), "rate": (f"{min(x['rate'] for x in L)}-{max(x['rate'] for x in L)}%" if rated else "always on (conditional)"),
               "value_pct": pct(st.mean(x["delta"] for x in L)),
               "value_per10_pct": (round(st.mean(x["delta"] / x["rate"] * 10 for x in rated) * 100, 2) if rated else None),
               "procs_per_fight": round(st.mean(x["procs"] for x in L), 2), "best_user": C[best["char"]]["name"], "best_user_pct": pct(best["delta"])})
sk.sort(key=lambda r: -r["value_pct"]); dump("skills", sk)
dump("skill_users", sorted([{"skill": s, "name": C[x["char"]]["name"], "rate": x["rate"], "value_pct": pct(x["delta"])} for s, L in A["skills"].items() for x in L], key=lambda r: -r["value_pct"]))
labels = {"+1hp": "+1 HP", "+1dmg": "+1 DMG", "+1df": "+1 DEF", "+5hit": "+5 HIT", "+5crt": "+5 CRT", "+5eva": "+5 EVA"}
srows = []
for lab, d in A["stats"].items():
    bk = max(d, key=d.get); wk = min(d, key=d.get)
    srows.append({"stat": labels[lab], "gain_pct": round(st.mean(d.values()) * 100, 2), "most": C[bk]["name"], "most_pct": pct(d[bk]), "least": C[wk]["name"], "least_pct": pct(d[wk])})
srows.sort(key=lambda r: -r["gain_pct"]); dump("stats", srows)
v = list(ov.values())
dump("summary", [{"characters": len(C), "fights_matrix": A["n"] * 2 * len(C) * (len(C) - 1) // 2,
                  "fights_per_pair": A["n"] * 2, "first_pct": pct(st.mean(A["first"].values())), "avg_turns": round(A["avg_turns"], 1),
                  "spread_sd": pct(st.pstdev(v)), "leader": rank[0]["name"], "leader_pct": rank[0]["win_pct"],
                  "last": rank[-1]["name"], "last_pct": rank[-1]["win_pct"], "n_ablation": A["n_abl"] * 2}])
