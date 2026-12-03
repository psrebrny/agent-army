#!/usr/bin/env bash
# setup.sh <workspace> — build one cell's isolated workspace.
# The workspace is a fresh git repo holding only the fixture product and the red-team skill files from the
# frozen commit, so an arm cannot read the answer key, this folder or the Agent Army records.
set -euo pipefail
WS="${1:?usage: setup.sh <workspace>}"
SHA=5925b84551c0bc9909eccbd60ea3f37ba821d12c
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$(git -C "$HERE" rev-parse --show-toplevel)"
[ -e "$WS" ] && { echo "refusing: $WS exists" >&2; exit 1; }
mkdir -p "$WS"
cp -R "$HERE/fixture/." "$WS/"
copy() { mkdir -p "$WS/$(dirname "$2")"; git -C "$SRC" show "$SHA:$1" >"$WS/$2"; }
copy .apm/skills/product-red-team/SKILL.md .skills/product-red-team/SKILL.md
copy .apm/skills/product/advisor-contract.md .skills/product/advisor-contract.md
git -C "$WS" init -q && git -C "$WS" add -A && git -C "$WS" -c user.name=exp -c user.email=exp@localhost \
  commit -qm "experiment inputs: TutorDesk fixture + red-team @ ${SHA:0:7}"
echo "workspace ready: $WS"
