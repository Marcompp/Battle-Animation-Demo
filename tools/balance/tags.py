"""Search words for each fighter, worked out from the game's files the way the character select screen does.

Used by stats_page.py and report_page.py for their search box and tag filter. The tags come from TAGS and
TAG_PARENTS in select.gd (nested, so a GHOUL is also UNDEAD), plus what the body and weapon say, the
animation system and the batch, as in _sel_shown_tags(). Nothing is run: the files are read as text, so a
class set up in an unusual way can miss a word the game would show.
"""
import re
from pathlib import Path

BATTLE = Path(__file__).resolve().parent.parent.parent / "scripts" / "battle"
CHARACTERS = BATTLE.parent / "characters"


def _const(src, name):
    """The body text of `const NAME := { ... }` in src."""
    start = src.index(f"const {name} := {{") + len(f"const {name} := {{")
    depth, i = 1, start
    while depth:
        depth += {"{": 1, "}": -1}.get(src[i], 0)
        i += 1
    return src[start:i - 1]


def _lists(body):
    """`"KEY": ["a", "b"]` entries as an ordered dict of key -> list."""
    return {k: re.findall(r'"([^"]+)"', v) for k, v in re.findall(r'"([^"]+)":\s*\[(.*?)\]', body, re.S)}


def _words(body):
    return dict(re.findall(r'"(\w+)":\s*"([^"]*)"', body))


def tags(ids):
    """Class id -> {"tags": [direct and shown tags, then implied ones], "words": text to search} for the given ids."""
    sel = (BATTLE / "select.gd").read_text(encoding="utf-8")
    base = (BATTLE / "base.gd").read_text(encoding="utf-8")
    roster = (BATTLE / "roster.gd").read_text(encoding="utf-8")
    groups, parents = _lists(_const(sel, "TAGS")), _lists(_const(sel, "TAG_PARENTS"))
    flag_words, weapon_words = _words(_const(sel, "SEL_FLAG_WORDS")), _words(_const(sel, "SEL_WEAPON_WORDS"))
    starts = {k: int(v) for k, v in re.findall(r'"(\w+)":\s*(\d+)', _const(sel, "BATCH_STARTS"))}
    order = re.findall(r'"(\w+)"', re.search(r"const CLASSES\b[^=]*=\s*\[(.*?)\]", base, re.S).group(1))
    crits = {m.group(1): m.group(2) for m in re.finditer(r'^\t"(\w+)": \{(.*?)(?=^\t"\w+": \{|^\})', _const_text(base, "CRITS"), re.S | re.M)}
    # class id -> roster variable, then each variable's weapon, flags and spells
    cls = dict(re.findall(r'"(\w+)": (\w+)', re.search(r"var r := \{(.*?)\}\n", roster, re.S).group(1)))
    weapon = {v: (w, "sword") for v, w in re.findall(r'var (\w+) := _make\("[^"]+", "([^"]+)"', roster)}
    wtype = dict(re.findall(r'\t(\w+)\.weapon_type = "(\w+)"', roster))
    flags = {}
    for v, f in re.findall(r"\t(\w+)\.(\w+) = true", roster):
        flags.setdefault(v, set()).add(f)
    spells = {v for v, s in re.findall(r"\t(\w+)\.spells = \[(.*?)\]", roster) if s.strip()}
    titles = dict(re.findall(r'"([^"]+)":\s*"([^"]+)"', _const(base, "CLASS_TITLES")))

    out, batch = {}, 0
    for c in order:
        batch = starts.get(c, batch)
        if c not in ids:
            continue
        v = cls.get(c, c)
        t = [g for g, members in groups.items() if c in members]
        add = lambda ws: [t.append(w) for w in ws.split() if w not in t]
        for flag in flag_words:
            if flag in flags.get(v, ()):
                add(flag_words[flag])
        wt = wtype.get(v, "sword")
        add(weapon_words.get(wt, ""))
        if '"ranged"' in crits.get(c, ""):
            add("RANGED")
        if v in spells:
            add("MAGIC")
        if not ("RANGED" in t or "MAGIC" in t):
            add("MELEE")
        drawn, has_crit = (CHARACTERS / f"{c}.gd").exists(), c in crits
        add(("NEWDRAW" if drawn else "OLDDRAW") + (" NEWCRIT" if has_crit else " OLDCRIT") + " " +
            ("NEWSYSTEM" if drawn and has_crit else "MIXEDSYSTEM" if drawn else "OLDSYSTEM"))
        add("ORIGINAL" if batch == 0 else f"BATCHED BATCH{batch}")
        shown = list(t)
        for tag in t:  # then everything they imply, however far up
            for p in parents.get(tag, []):
                if p not in t:
                    t.append(p)
        out[c] = {"tags": t, "shown": shown, "weapon": weapon.get(v, ("", ""))[0], "wtype": wt, "title": titles.get(c, "")}
    return out


def _const_text(src, name):
    return _const(src, name) + "\n}"


def search_fields(info, name, cls, cid, skills):
    """The `find` text and `tags` a page row needs for the search box and tag filter (see filter.js)."""
    find = " ".join([name, cls, info["title"], cid, info["weapon"], info["wtype"], *skills, *info["tags"]]).lower()
    return {"find": find, "tags": info["tags"]}


def add_filter(page):
    """Fill the page template's /*FILTER_CSS*/ and /*FILTER_JS*/ marks with filter.css and filter.js."""
    here = Path(__file__).resolve().parent
    return (page.replace("/*FILTER_CSS*/", (here / "filter.css").read_text(encoding="utf-8"))
                .replace("/*FILTER_JS*/", (here / "filter.js").read_text(encoding="utf-8")))
