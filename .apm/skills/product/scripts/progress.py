#!/usr/bin/env python3
"""Render the /product journey as a progress block (stdlib only, no repo access).

    python3 progress.py [--name TEXT] [--next N] N=state[:note] ... (one argument per stage)

The model judges each stage from the records; this script only draws, so the bar always matches the map.
Stage names come from the stage map in ../SKILL.md. States: done, partial, stale, missing, skipped.
The count is stages done out of stages that apply (skipped ones leave the total); it is evidence, not time.
"""
import re
import sys
from pathlib import Path

STATES = ("done", "partial", "stale", "missing", "skipped")
CELL = {"done": "█", "partial": "▒", "stale": "!", "missing": "░", "skipped": "·"}
MARK = {"done": "✅", "partial": "◐", "stale": "⚠️", "missing": "○", "skipped": "–"}


def stage_names():
    names = {}
    for line in (Path(__file__).resolve().parent.parent / "SKILL.md").read_text().splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("| ") and len(cells) == 5 and cells[0].isdigit():
            names[int(cells[0])] = cells[1]
    if sorted(names) != list(range(1, len(names) + 1)):
        sys.exit("progress.py: the stage map in SKILL.md is not numbered 1..N")
    return names


def parse(argv, names):
    name, nxt, states, notes = "", None, {}, {}
    args = iter(argv)
    for a in args:
        if a == "--name":
            name = next(args, "")
        elif a == "--next":
            nxt = next(args, "")
        else:
            m = re.fullmatch(r"(\d+)=(\w+)(?::(.*))?", a)
            if not m:
                sys.exit(f"progress.py: cannot read '{a}' (expected N=state or N=state:note)")
            n, state = int(m[1]), m[2]
            if n not in names:
                sys.exit(f"progress.py: no stage {n} (stages are 1..{len(names)})")
            if state not in STATES:
                sys.exit(f"progress.py: stage {n} state '{state}' is not one of {', '.join(STATES)}")
            if n in states:
                sys.exit(f"progress.py: stage {n} given twice")
            states[n], notes[n] = state, (m[3] or "").strip()
    missing = [n for n in names if n not in states]
    if missing:
        sys.exit(f"progress.py: no state for stage(s) {', '.join(map(str, missing))}; give every stage one")
    if nxt is not None and (not nxt.isdigit() or int(nxt) not in names):
        sys.exit(f"progress.py: --next must be a stage number 1..{len(names)}")
    return name, (int(nxt) if nxt else None), states, notes


def render(name, nxt, names, states, notes):
    counts = {s: sum(1 for n in names if states[n] == s) for s in STATES}
    applies = len(names) - counts["skipped"]
    parts = [f"done {counts['done']} of {applies}"]
    parts += [f"{counts[s]} {s}" for s in STATES[1:] if counts[s]]
    out = ["Product journey" + (f" · {name}" if name else "")]
    out.append("Stages  " + "".join(CELL[states[n]] for n in names) + "  " + " · ".join(parts))
    out.append("")
    ns = list(names)
    i = 0
    while i < len(ns):
        j = i
        while j + 1 < len(ns) and (states[ns[j + 1]], notes[ns[j + 1]]) == (states[ns[i]], notes[ns[i]]):
            j += 1
        first, last = ns[i], ns[j]
        span = [first] if first == last else [first, last] if j - i > 1 else ns[i : j + 1]
        label = (f"{first}" if first == last else f"{first}–{last}") + " "
        text = (" … " if j - i > 1 else " · ").join(names[n] for n in span)
        mark = "▶" if nxt is not None and first <= nxt <= last else " "
        line = f"{mark}{label:<6}{MARK[states[first]]} {text}"
        if notes[first]:
            line += f" — {notes[first]}"
        out.append(line)
        i = j + 1
    return "\n".join(out)


if __name__ == "__main__":
    names = stage_names()
    name, nxt, states, notes = parse(sys.argv[1:], names)
    print(render(name, nxt, names, states, notes))
