"""Draw the cast's stats as a web page: spread, averages, tiers and rankings.

usage: python tools/balance/stats_page.py [--no-open]

Writes out/roster_stats.html and opens it in the browser. Stats come straight from roster.gd, so
re-run after changing them. Win rates are read from analyze_out.txt (the last simulation's results);
nothing is simulated here.
"""
import datetime, json, re, sys, webbrowser
from pathlib import Path

sys.dont_write_bytecode = True  # __pycache__ is tracked by git here
import sim
import tags

HERE = Path(__file__).resolve().parent
BATTLE = HERE.parent.parent / "scripts" / "battle"
OUT = HERE / "out" / "roster_stats.html"


def class_titles():
    """Class id -> the title shown on screen, from CLASS_TITLES in base.gd."""
    src = (BATTLE / "base.gd").read_text(encoding="utf-8")
    block = re.search(r"const CLASS_TITLES := \{(.*?)\}", src, re.S).group(1)
    return dict(re.findall(r'"([^"]+)":\s*"([^"]+)"', block))


def win_rates():
    """Class id -> win % from the RANKING section of analyze_out.txt."""
    path = HERE / "analyze_out.txt"
    if not path.exists():
        return {}
    text = path.read_text(encoding="utf-8-sig")
    return {k: float(w) for k, w in re.findall(r"^\d+\|([^|]+)\|[^|]+\|([\d.]+)\|\d+/\d+\|", text, re.M)}


def main():
    cast = sim.load([BATTLE / "roster.gd", BATTLE / "scenes.gd"])
    titles, wins = class_titles(), win_rates()
    info = tags.tags(set(cast))
    rows = [{**tags.search_fields(info[k], f["name"], titles.get(k, k.upper()), k, f["skills"]), "id": k, "name": f["name"], "cls": titles.get(k, k.upper()), "wt": f["wt"],
             "hp": f["hp"], "dmg": f["dmg"], "hit": f["hit"], "crt": f["crt"], "def": f["df"], "eva": f["eva"],
             "win": wins.get(k), "skills": f["skills"]} for k, f in cast.items()]
    data = json.dumps({"made": datetime.datetime.now().strftime("%Y-%m-%d %H:%M"), "rows": rows})
    page = tags.add_filter((HERE / "stats_template.html").read_text(encoding="utf-8"))
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(page.replace("/*DATA*/null", data.replace("</", "<\\/")), encoding="utf-8")
    no_win = sum(r["win"] is None for r in rows)
    print(f"{len(rows)} fighters -> {OUT}" + (f" ({no_win} not in analyze_out.txt: no win rate)" if no_win else ""))
    if "--no-open" not in sys.argv:
        webbrowser.open(OUT.as_uri())


if __name__ == "__main__":
    main()
