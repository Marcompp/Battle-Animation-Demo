# Elo-style ratings from the sim's matchup grid (reads analysis.json, writes out/elo*.json).
# Each pairing is one game: a win rate over the cutoff is a win, under (100 - cutoff) a loss, between is a draw (half a win).
# Ratings are a Bradley-Terry model, i.e. a logistic regression of results on "who is playing", fitted by Newton's method.
import json, numpy as np
A = json.load(open("analysis.json")); C = A["chars"]; W = A["W"]; ov = A["overall"]
K = sorted(C); n = len(K); CUTOFFS = [50, 51, 52, 53, 54, 55, 57, 60]; SCALE = 400 / np.log(10)
P = np.array([[W[x][y] if x != y else 0.5 for y in K] for x in K]) * 100
off = ~np.eye(n, dtype=bool)

def results(cut):
    S = np.where(P > cut + 1e-9, 1.0, np.where(P < 100 - cut - 1e-9, 0.0, 0.5)); S[~off] = 0
    return S

def fit(S):
    r = np.zeros(n)
    for _ in range(100):
        E = 1 / (1 + np.exp(-(r[:, None] - r[None, :]))); V = E * (1 - E) * off
        g = S.sum(1) - (E * off).sum(1)
        H = np.diag(V.sum(1)) - V + 1.0 / n  # the added constant pins the average rating
        step = np.linalg.solve(H, g); r += step; r -= r.mean()
        if abs(step).max() < 1e-10: break
    se = np.sqrt(np.clip(np.diag(np.linalg.inv(H)) - 1.0 / n, 0, None))
    return r, E, se

if __name__ == "__main__":
    wr = {k: i + 1 for i, k in enumerate(sorted(K, key=lambda k: -ov[k]))}
    rows, summ, ups = [], [], []
    for cut in CUTOFFS:
        S = results(cut); r, E, se = fit(S); order = np.argsort(-r, kind="stable"); rank = np.empty(n, int); rank[order] = range(1, n + 1)
        w = ((S == 1) & off).sum(1); l = ((S == 0) & off).sum(1); d = n - 1 - w - l
        for i in order:
            rows.append({"cutoff": cut, "rank": int(rank[i]), "name": C[K[i]]["name"], "class": K[i], "elo": int(round(1500 + SCALE * r[i])), "margin": int(round(1.96 * SCALE * se[i])),
                         "wins": int(w[i]), "draws": int(d[i]), "losses": int(l[i]), "win_pct": round(ov[K[i]] * 100, 1), "win_rank": wr[K[i]], "move": wr[K[i]] - int(rank[i])})
        iu = np.triu_indices(n, 1); s = S[iu]; e = E[iu]; dec = s != 0.5
        summ.append({"cutoff": cut, "leader": C[K[order[0]]]["name"], "leader_elo": int(round(1500 + SCALE * r[order[0]])), "last": C[K[order[-1]]]["name"], "last_elo": int(round(1500 + SCALE * r[order[-1]])),
                     "pairings": len(s), "draws": int((~dec).sum()), "draw_pct": round(100 * (~dec).mean(), 1), "upset_pct": round(100 * ((s[dec] > .5) != (e[dec] > .5)).mean(), 1), "sd": int(round(SCALE * r.std()))})
        U = sorted(((E[i, j], i, j) for i in range(n) for j in range(n) if i != j and S[i, j] == 1))[:15]
        ups += [{"cutoff": cut, "winner": C[K[i]]["name"], "winner_elo": int(round(1500 + SCALE * r[i])), "loser": C[K[j]]["name"], "loser_elo": int(round(1500 + SCALE * r[j])), "expected_pct": round(100 * e, 1), "sim_pct": round(P[i, j], 1)} for e, i, j in U]
    meta = [{"label": "elo.py", "value": open("elo.py").read(), "type": "code", "lang": "python"}, {"label": "Input", "value": "analysis.json: the balance sim's win rate for every pairing"}]
    for name, rr in (("elo", rows), ("elo_summary", summ), ("elo_upsets", ups)): json.dump({"rows": rr, "meta": meta}, open(f"out/{name}.json", "w"))
    for s in summ: print(s)
    R = [x for x in rows if x["cutoff"] == 53]; show = lambda q: [(x["rank"], x["name"], x["elo"], x["margin"], f"{x['wins']}-{x['draws']}-{x['losses']}", x["win_rank"], x["move"]) for x in q]
    print("top", show(R[:20])); print("bottom", show(R[-12:])); print("risers", show(sorted(R, key=lambda x: -x["move"])[:10])); print("fallers", show(sorted(R, key=lambda x: x["move"])[:10]))
    print("upsets", [x for x in ups if x["cutoff"] == 53][:8])
    f = lambda c: np.array([x["rank"] for x in sorted((y for y in rows if y["cutoff"] == c), key=lambda y: y["class"])])
    print("max rank shift vs 53", {c: int(abs(f(c) - f(53)).max()) for c in CUTOFFS}, "corr w/ win rank", round(np.corrcoef(f(53), [wr[k] for k in K])[0, 1], 3), "median move", np.median(abs(f(53) - np.array([wr[k] for k in K]))))
