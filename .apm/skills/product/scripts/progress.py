#!/usr/bin/env python3
"""Render the /product journey as a Markdown table (stdlib only, no repo access).

    python3 progress.py [--name TEXT] [--next N] [--changed N,N...] \
        "N=state;last move;what moved;what is missing;record" ... (one argument per stage) \
        [--task "W-n;status;outcome;ADR-NNN or -" ...]

The model judges each stage from the records and git; this script only draws, so the table always matches
the map. Stage names come from the stage map in ../SKILL.md. States: done, partial, stale, missing, skipped.
The last move is the date of the record's last commit as DD.MM.YYYY; --changed marks stages whose record
changed since the previous snapshot with ↑. A `done` stage has nothing missing; every other stage says what
is missing. Consecutive stages with the same state and text and no move or record share one row.
Each --task adds a row to a second table, the work items grouped by status (proposed, ready, in progress,
delivered) with the ADR each follows from, or - for work that follows from none (a fix, a spike): a view of the
work items, never a second record.
There is deliberately no completion count: a product keeps growing, so the table shows movement, not a bar.
"""
import re
import sys
from pathlib import Path

STATES = ("done", "partial", "stale", "missing", "skipped")
HEAD = ("#", "Stage", "Last move", "What moved", "What is missing", "Record")
TASK_STATES = ("proposed", "ready", "in progress", "delivered")
TASK_HEAD = ("Task", "Outcome", "Status", "Decision")


def stage_names():
    names = {}
    for line in (Path(__file__).resolve().parent.parent / "SKILL.md").read_text().splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("| ") and len(cells) == 5 and cells[0].isdigit():
            names[int(cells[0])] = cells[1]
    if sorted(names) != list(range(1, len(names) + 1)):
        sys.exit("progress.py: the stage map in SKILL.md is not numbered 1..N")
    return names


def numbers(text, names, flag):
    out = set()
    for part in filter(None, (p.strip() for p in text.split(","))):
        if not part.isdigit() or int(part) not in names:
            sys.exit(f"progress.py: {flag} takes stage numbers 1..{len(names)}, got '{part}'")
        out.add(int(part))
    return out


def parse(argv, names):
    name, nxt, changed, rows, tasks = "", None, set(), {}, {}
    args = iter(argv)
    for a in args:
        if a == "--task":
            f = [x.strip().replace("|", "/") for x in next(args, "").split(";")]
            if len(f) != 4 or not re.fullmatch(r"W-\d+", f[0]):
                sys.exit("progress.py: --task takes 'W-n;status;outcome;ADR-NNN or -'")
            if f[1] not in TASK_STATES:
                sys.exit(f"progress.py: task {f[0]} status '{f[1]}' is not one of {', '.join(TASK_STATES)}")
            if not f[2] or not re.fullmatch(r"ADR-\d+|-", f[3]):
                sys.exit(f"progress.py: task {f[0]} needs an outcome and an ADR id or -")
            if f[0] in tasks:
                sys.exit(f"progress.py: task {f[0]} given twice")
            tasks[f[0]] = (f[2], f[1], f[3])
        elif a == "--name":
            name = next(args, "")
        elif a == "--next":
            nxt = numbers(next(args, ""), names, "--next")
            if len(nxt) != 1:
                sys.exit("progress.py: --next takes one stage number")
            nxt = nxt.pop()
        elif a == "--changed":
            changed = numbers(next(args, ""), names, "--changed")
        else:
            m = re.fullmatch(r"(\d+)=(\w+)(?:;(.*))?", a, re.S)
            if not m:
                sys.exit(f"progress.py: cannot read '{a}' (expected N=state;last move;moved;missing;record)")
            n, state = int(m[1]), m[2]
            if n not in names:
                sys.exit(f"progress.py: no stage {n} (stages are 1..{len(names)})")
            if state not in STATES:
                sys.exit(f"progress.py: stage {n} state '{state}' is not one of {', '.join(STATES)}")
            if n in rows:
                sys.exit(f"progress.py: stage {n} given twice")
            fields = [f.strip().replace("|", "/") for f in (m[3] or "").split(";", 3)]
            date, moved, missing, record = (fields + ["", "", "", ""])[:4]
            if date and not re.fullmatch(r"\d{2}\.\d{2}\.\d{4}", date):
                sys.exit(f"progress.py: stage {n} last move '{date}' is not DD.MM.YYYY")
            if state == "done" and missing:
                sys.exit(f"progress.py: stage {n} is done but names something missing; pick one")
            if state != "done" and not missing:
                sys.exit(f"progress.py: stage {n} is {state}: say what is missing (or why it is skipped)")
            rows[n] = (state, date, moved, missing, record)
    absent = [n for n in names if n not in rows]
    if absent:
        sys.exit(f"progress.py: no state for stage(s) {', '.join(map(str, absent))}; give every stage one")
    if changed - {n for n in rows if rows[n][1]}:
        sys.exit("progress.py: --changed names a stage with no last move date")
    return name, nxt, changed, rows, tasks


def render_tasks(tasks):
    out = ["", "**Tasks**", "", "| " + " | ".join(TASK_HEAD) + " |", "|" + "---|" * len(TASK_HEAD)]
    order = sorted(tasks, key=lambda t: (TASK_STATES.index(tasks[t][1]), int(t[2:])))
    for t in order:
        outcome, status, adr = tasks[t]
        out.append(f"| {t} | {outcome} | {status} | {adr if adr != '-' else '—'} |")
    return "\n".join(out)


def render(name, nxt, changed, names, rows):
    out = ["**Product journey" + (f" · {name}" if name else "") + "**", ""]
    out.append("| " + " | ".join(HEAD) + " |")
    out.append("|" + "---|" * len(HEAD))
    ns = list(names)
    i = 0
    while i < len(ns):
        j = i
        quiet = lambda n: not rows[n][1] and not rows[n][2] and not rows[n][4]
        while j + 1 < len(ns) and quiet(ns[i]) and quiet(ns[j + 1]) and rows[ns[j + 1]] == rows[ns[i]]:
            j += 1
        first, last = ns[i], ns[j]
        state, date, moved, missing, record = rows[first]
        num = f"{first}" if first == last else f"{first}–{last}"
        if nxt is not None and first <= nxt <= last:
            num = "▶ " + num
        stage = names[first] if first == last else f"{names[first]} … {names[last]}"
        when = ("↑ " if first in changed else "") + (date or "—")
        out.append(f"| {num} | {stage} | {when} | {moved or '—'} | {missing or '—'} | {record or '—'} |")
        i = j + 1
    return "\n".join(out)


if __name__ == "__main__":
    names = stage_names()
    name, nxt, changed, rows, tasks = parse(sys.argv[1:], names)
    print(render(name, nxt, changed, names, rows) + ("\n" + render_tasks(tasks) if tasks else ""))
