"""What each skill is worth against holders of each other skill, for report_page.py.

sim.py tests a skill by removing it from each holder and re-fighting the whole roster. results.json only
keeps the average over all opponents, but sim_cache.pickle still has every pairing. This reads them back
from there; it never fights anything. The answer is kept in out/skill_matchups.json until the next sim
(or, if the cache lacked any of the fights, until the cache or the sim's code changes).
"""
import copy, gc, json, os, zlib
from multiprocessing import Pool
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
KEPT = HERE / "out" / "skill_matchups.json"
# 95% two-sided t values for 1, 2, 3... degrees of freedom: small groups need a wider margin
T95 = [12.71, 4.30, 3.18, 2.78, 2.57, 2.45, 2.36, 2.31, 2.26, 2.23, 2.20, 2.18, 2.16, 2.14, 2.13]


class _LazyPool:
    """Stands in for a Pool in sim.job_keys(), starting processes only if there is work for them: usually
    the sim has already saved every rule digest."""
    def map(self, f, items, chunksize):
        if not items:
            return []
        with Pool() as pool:
            return pool.map(f, items, chunksize=chunksize)


def _pair_values(R):
    """Win points (0-1) each holder loses against each opponent without each skill, or None if the
    cache lacks any of the fights. Returns {skill: {holder: array over sorted fighters, NaN for itself}}."""
    os.environ["PYTHONDONTWRITEBYTECODE"] = "1"  # for the pool's processes: __pycache__ is tracked by git
    import sim
    cache = sim.load_cache()
    if not cache:
        return None
    C, n = R["chars"], R["n_abl"]
    keys = sorted(C)
    # the same jobs, seeds included, as the variants part of sim.py
    jobs, where = [], []
    for k in keys:
        for s in [None, *C[k]["skills"]]:
            v = copy.deepcopy(C[k])
            if s is not None:
                del v["skills"][s]
            for j, y in enumerate(keys):
                if y != k:
                    jobs.append((v, C[y], n, zlib.crc32(f"{k}|{y}|2".encode()), False))
                    where.append((k, s, j))
    # a changed rule or skill usually shows in a small sample, which saves working out a million keys
    if any(key not in cache for key in sim.job_keys(_LazyPool(), jobs[::199])):
        return None
    job_keys = sim.job_keys(_LazyPool(), jobs)
    won = {}
    for (k, s, j), key in zip(where, job_keys):
        if key not in cache:
            return None
        row = won.setdefault((k, s), np.full(len(keys), np.nan))
        r = cache[key]  # x's wins going first and second, ..., then draws (half a win each)
        row[j] = (r[0] + r[1] + sum(r[4:6]) / 2) / (2 * n)
    out = {}
    for (k, s), row in won.items():
        if s is not None:
            out.setdefault(s, {})[k] = won[k, None] - row
    return out


def _error(groups):
    """Margin of error of the mean of some group means (95%), or None for a single group."""
    n = len(groups)
    return None if n < 2 else (T95[n - 2] if n - 2 < len(T95) else 1.96) * np.std(groups, ddof=1) / n ** .5


def _cells(A, values, skills):
    """Per skill (row) and opposing skill (column): [worth, worth minus the same holders' usual worth,
    margin of that difference, holders' win %, pairings], in win points; None if no pairing exists."""
    C, W, keys = A["chars"], A["W"], sorted(A["chars"])
    has = {s: np.array([s in C[k]["skills"] for k in keys]) for s in skills}
    pct = lambda x: round(float(x) * 100, 1)
    grid = []
    for a in skills:
        holders = list(values[a])
        V = np.array([values[a][k] for k in holders])
        extra = V - np.nanmean(V, axis=1, keepdims=True)
        wins = np.array([[W[k].get(y, np.nan) for y in keys] for k in holders])
        row = []
        for b in skills:
            v, e = V[:, has[b]], extra[:, has[b]]
            ok = ~np.isnan(v)
            if not ok.any():
                row.append(None)
                continue
            # luck of which fighters happen to hold each skill, on both sides
            sides = [_error([np.nanmean(r) for r in m if not np.isnan(r).all()]) for m in (e, e.T)]
            margin = None if None in sides else pct(np.hypot(*sides))
            row.append([pct(v[ok].mean()), pct(e[ok].mean()), margin, pct(wins[:, has[b]][ok].mean()), int(ok.sum())])
        grid.append(row)
    return grid


def _cache_stamp():
    """Changes whenever a lookup that failed might succeed: a new cache, or other rules."""
    files = [HERE / f for f in ("sim_cache.pickle", "sim.py", "rules_key.py")]
    return [f.stat().st_mtime_ns if f.exists() else 0 for f in files]


def grid(A, skills):
    """The skill grid, rows and columns in the order of `skills`; None if the cache no longer has the
    last simulation's fights (sim.py was changed, or the cache deleted, since it ran)."""
    res = HERE / "results.json"
    stamp = [res.stat().st_mtime_ns, Path(__file__).stat().st_mtime_ns, skills]
    if KEPT.exists():
        kept = json.loads(KEPT.read_text())
        if kept["stamp"] == stamp and (kept["grid"] is not None or kept.get("cache") == _cache_stamp()):
            return kept["grid"]
    print("Reading skill matchups from the sim's cache...", flush=True)
    cache_stamp = _cache_stamp()  # before reading, in case a sim finishes meanwhile
    gc.disable()  # millions of small objects and no cycles: collecting only slows this down
    try:
        values = _pair_values(json.loads(res.read_text()))
    finally:
        gc.enable()
    cells = None if values is None else _cells(A, values, skills)
    KEPT.parent.mkdir(exist_ok=True)
    KEPT.write_text(json.dumps({"stamp": stamp, "cache": cache_stamp, "grid": cells}))
    return cells
