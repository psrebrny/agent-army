#!/usr/bin/env python3
"""Render the /product map as one Markdown table (stdlib only, no repo access).

    python3 progress.py [--name TEXT] [--now "N=what;where it stands;record" ...] \
        --next "N=what;why now;record" ... [--along "N=what changes" ...] \
        --before "RELEASE" "N=state;evidence or what is missing;record" ... [--before ...]

The model judges the records; this script only draws, so the map always has the same shape. N is a stage number;
stage names, the releases and which gates a release needs come from the stage map in ../SKILL.md (its "Needed
before" column starts with the release). The first --next is the recommended step (▶). Every gate the map names
for a release given with --before must be there, so none is forgotten; other gates may be added.
Gate states: holds (say the evidence), open, stale, skipped (say what is missing or why).
There is deliberately no count and no "done": stages are areas the work returns to in every cycle.
"""
import re
import sys
from pathlib import Path

RELEASES = ("first use", "other users", "selling")
STATES = ("holds", "open", "stale", "skipped")
HEAD = ("When", "What", "Where it stands", "Record")


def fail(msg):
    sys.exit(f"progress.py: {msg}")


def stage_map():
    names, gates = {}, {r: [] for r in RELEASES}
    for line in (Path(__file__).resolve().parent.parent / "SKILL.md").read_text(encoding="utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("| ") and len(cells) == 5 and cells[0].isdigit():
            n = int(cells[0])
            names[n] = cells[1]
            release = cells[4].split(";")[0].strip()
            if release in gates:
                gates[release].append(n)
            elif release != "—":
                fail(f"the stage map's 'Needed before' for stage {n} starts with '{release}', not a release or —")
    if not names or sorted(names) != list(range(1, len(names) + 1)):
        fail("the stage map in SKILL.md is not numbered 1..N")
    return names, gates


def fields(text, names, flag, count):
    m = re.fullmatch(r"(\d+)=(.*)", text, re.S)
    if not m:
        fail(f"cannot read '{text}' (expected N=... for {flag})")
    n = int(m[1])
    if n not in names:
        fail(f"no stage {n} (stages are 1..{len(names)})")
    parts = [" ".join(p.split()).replace("|", "/") for p in m[2].split(";", count - 1)]
    parts += [""] * (count - len(parts))
    if not parts[0]:
        fail(f"{flag} for stage {n} is empty")
    return n, parts


def parse(argv, names, gates):
    name, now, nxt, along, before = "", [], [], [], {}
    release = None
    args = iter(argv)
    for a in args:
        if a in ("--name", "--now", "--next", "--along", "--before"):
            value = next(args, None)
            if value is None:
                fail(f"{a} needs a value")
            release = None
            if a == "--name":
                name = value
            elif a == "--before":
                if value not in RELEASES:
                    fail(f"release '{value}' is not one of {', '.join(RELEASES)}")
                if value in before:
                    fail(f"release '{value}' given twice")
                release, before[value] = value, {}
            elif a == "--along":
                along.append(fields(value, names, a, 1))
            else:
                (now if a == "--now" else nxt).append(fields(value, names, a, 3))
        elif release is None:
            fail(f"cannot read '{a}' (a gate goes after --before RELEASE)")
        else:
            n, (state, why, record) = fields(a, names, "a gate", 3)
            if state not in STATES:
                fail(f"stage {n} state '{state}' is not one of {', '.join(STATES)}")
            if not why:
                fail(f"stage {n} is {state}: say " + ("the evidence" if state == "holds" else "what is missing, or why"))
            if n in before[release]:
                fail(f"stage {n} given twice before {release}")
            before[release][n] = (state, why, record)
    if not nxt:
        fail("give at least one --next: the recommended step")
    if not before:
        fail("give at least one --before: the next release and its gates")
    for r, given in before.items():
        absent = [f"{n} {names[n]}" for n in gates[r] if n not in given]
        if absent:
            fail(f"no state before {r} for {', '.join(absent)}")
    return name, now, nxt, along, before


def render(name, now, nxt, along, before, names):
    out = ["**Product map" + (f" · {name}" if name else "") + "**", ""]
    row = lambda *cells: out.append("| " + " | ".join(c or "—" for c in cells) + " |")
    row(*HEAD)
    out.append("|" + "---|" * len(HEAD))
    for n, (what, where, record) in now:
        row("Now", f"{what} ({n} {names[n]})", where, record)
    for i, (n, (what, why, record)) in enumerate(nxt):
        row("▶ Next" if i == 0 else "Next", f"{what} ({n} {names[n]})", why, record)
    for n, (what,) in along:
        row("Along the way", f"{n} {names[n]}", what, "")
    for release in (r for r in RELEASES if r in before):
        for n in sorted(before[release]):
            state, why, record = before[release][n]
            row(f"Before {release}", f"{n} {names[n]}", f"{state}: {why}", record)
    return "\n".join(out)


if __name__ == "__main__":
    names, gates = stage_map()
    print(render(*parse(sys.argv[1:], names, gates), names))
