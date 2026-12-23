"""Write data/sim_winrates.json for the game's bracket "sim" seeding: each class's win % from the
RANKING section of tools/balance/analyze_out.txt (the last simulation's results).

    python -I tools/balance/export_winrates.py

It only reads analyze_out.txt: it never runs sim.py. Re-run it after a new simulation.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def main():
    rates = {}
    on = False
    with open(os.path.join(HERE, "analyze_out.txt"), encoding="utf-8-sig") as f:
        for line in f:
            if line.startswith("== RANKING"):
                on = True
                continue
            if on and line.startswith("=="):
                break
            parts = line.strip().split("|")
            if on and len(parts) >= 4:
                rates[parts[1]] = float(parts[3])  # rank|id|name|win%|...
    out = os.path.join(ROOT, "data", "sim_winrates.json")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(rates, f, indent=0, sort_keys=True)
    print("wrote %d classes to %s" % (len(rates), out))


if __name__ == "__main__":
    main()
