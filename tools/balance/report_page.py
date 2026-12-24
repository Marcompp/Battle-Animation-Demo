"""Draw the last balance simulation as a web page: fighters, matchups, skills, skill matchups, stat value and Elo.

usage: python tools/balance/report_page.py [--no-open]

Writes out/balance_report.html and opens it in the browser. Everything comes from results.json (what
sim.py last wrote) and, for skill matchups, its cache; nothing is simulated here. analysis.json is
rebuilt first if it is older.
"""
import datetime, json, os, subprocess, sys, webbrowser
from pathlib import Path

sys.dont_write_bytecode = True  # __pycache__ is tracked by git here
# before numpy loads: on many cores its threads get in each other's way and make the Elo fits 25 times slower
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np
import skill_matchups
import stats_page
import tags

HERE = Path(__file__).resolve().parent
OUT = HERE / "out" / "balance_report.html"


def analysis():
    """analysis.json, re-made by analyze.py when results.json is newer."""
    res, ana = HERE / "results.json", HERE / "analysis.json"
    if not res.exists():
        sys.exit("No results.json: run the simulation (sim.py) first.")
    if not ana.exists() or ana.stat().st_mtime < res.stat().st_mtime:
        subprocess.run([sys.executable, "-B", "analyze.py"], cwd=HERE, check=True, stdout=subprocess.DEVNULL)
    return json.loads(ana.read_text())


def build(A):
    """The page's data: one row per fighter (best win rate first), the matchup grid, skills and Elo."""
    os.chdir(HERE)  # elo.py opens analysis.json by a relative path
    import elo
    pct = lambda x: round(x * 100, 1)
    C, W, ov, var = A["chars"], A["W"], A["overall"], A["var"]
    keys = sorted(C, key=lambda k: -ov[k])
    at = {k: i for i, k in enumerate(keys)}
    titles = stats_page.class_titles()
    bumps = list(A["stats"])
    skills = list(A["skills"])

    ratings = {}
    for cut in elo.CUTOFFS:
        S = elo.results(cut)
        r, E, se = elo.fit(S)
        ratings[cut] = {k: [int(round(1500 + elo.SCALE * r[i])), int(round(1.96 * elo.SCALE * se[i])),
                            int(((S[i] == 1) & elo.off[i]).sum()), int(((S[i] == 0) & elo.off[i]).sum())]
                        for i, k in enumerate(elo.K)}
        dec = (S != 0.5) & np.triu(elo.off)
        ratings[cut]["_"] = {
            "draw_pct": round(float(100 * (S[np.triu(elo.off)] == 0.5).mean()), 1),
            "upset_pct": round(float(100 * ((S[dec] > .5) != (E[dec] > .5)).mean()), 1),
            "upsets": [[at[elo.K[i]], at[elo.K[j]], pct(float(e)), round(float(elo.P[i, j]), 1)] for e, i, j in
                       sorted((E[i, j], i, j) for i, j in zip(*np.nonzero((S == 1) & elo.off)))[:25]]}

    info = tags.tags(set(keys))
    fighters = []
    for k in keys:
        c = C[k]
        fighters.append({
            **tags.search_fields(info[k], c["name"], titles.get(k, k.upper()), k, c["skills"]), "id": k, "name": c["name"], "cls": titles.get(k, k.upper()), "wt": c["wt"],
            "hp": c["hp"], "dmg": c["dmg"], "hit": c["hit"], "crt": c["crt"], "def": c["df"], "eva": c["eva"],
            "win": pct(ov[k]), "drawn": pct(A.get("drawn", {}).get(k, 0)), "first": pct(A["first"][k]), "second": pct(A["second"][k]),
            "skills": [[skills.index(s), rate, pct(var[k]["base"] - var[k]["-" + s])] for s, rate in c["skills"].items()],
            "bumps": [pct(A["stats"][b][k]) for b in bumps]})
    cut_rows = {cut: {"rows": [v[k] for k in keys], **v["_"]} for cut, v in ratings.items()}
    holders = [{"name": s, "procs": round(sum(x["procs"] for x in A["skills"][s]) / len(A["skills"][s]), 2)} for s in skills]
    made = datetime.datetime.fromtimestamp((HERE / "results.json").stat().st_mtime).strftime("%Y-%m-%d %H:%M")
    # pairings that had draws, as [row, column, % of fights drawn], once each
    draws = [[at[x], at[y], pct(d)] for x, row in A.get("D", {}).items() for y, d in row.items() if at[x] < at[y]]
    return {"made": made, "draws": draws, "turns": round(A["avg_turns"], 1), "perPair": A["n"] * 2, "perTest": A["n_abl"] * 2,
            "fighters": fighters, "skills": holders, "skillGrid": skill_matchups.grid(A, skills), "bumps": bumps, "elo": cut_rows,
            "grid": [[None if x == y else pct(W[x][y]) for y in keys] for x in keys]}


def main():
    data = json.dumps(build(analysis()), separators=(",", ":"))
    page = tags.add_filter((HERE / "report_template.html").read_text(encoding="utf-8"))
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(page.replace("/*DATA*/null", data.replace("</", "<\\/")), encoding="utf-8")
    print(f"Balance report -> {OUT}")
    if "--no-open" not in sys.argv:
        webbrowser.open(OUT.as_uri())


if __name__ == "__main__":
    main()
