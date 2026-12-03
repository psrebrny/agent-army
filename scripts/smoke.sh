#!/usr/bin/env bash
# Deterministic smoke tests: the shipped helper script on a scratch repository, and a real APM install
# of the package. Offline apart from the local `apm` executable; no LLM.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOVALS="$ROOT/.apm/skills/deliver/scripts/removals.py"
PROGRESS="$ROOT/.apm/skills/product/scripts/progress.py"
PASS=0; FAIL=0
ok(){ printf '  \033[32m✓\033[0m %s\n' "$1"; PASS=$((PASS+1)); }
bad(){ printf '  \033[31m✗\033[0m %s\n' "$1"; FAIL=$((FAIL+1)); }

WORK="$(mktemp -d "${TMPDIR:-/tmp}/agent-army-smoke.XXXXXX")"
cleanup(){ [ -n "${KEEP_WORK:-}" ] && echo "kept $WORK" || rm -rf "$WORK"; }
trap cleanup EXIT
init_repo(){
  local dir="$1"
  mkdir -p "$dir"
  (cd "$dir" && git init -q && git config user.email smoke@example.test && git config user.name smoke)
}

printf '\n\033[1mGATE 1 · removal list for the review packet\033[0m\n'
REPO="$WORK/removals"; init_repo "$REPO"
(
  cd "$REPO" || exit 1
  printf 'def keep():\n    return 1\n\ndef dropped_by_commit():\n    return 2\n' > committed.py
  printf 'def dropped_in_worktree():\n    return 3\n' > worktree.py
  printf 'doomed = True\n' > deleted.py
  printf 'moved = True\n' > old_name.py
  git add . && git commit -qm base && git tag base
  printf 'def keep():\n    return 1\n' > committed.py && git commit -qam 'drop a function'
  printf 'def replacement():\n    return 4\n' > worktree.py
  git rm -q deleted.py && git mv old_name.py new_name.py
)
OUT="$(cd "$REPO" && python3 "$REMOVALS" base 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "removals.py exits 0" || bad "removals.py failed: $OUT"
for needle in deleted.py old_name.py dropped_by_commit dropped_in_worktree; do
  case "$OUT" in
    *"$needle"*) ok "lists $needle" ;;
    *) bad "removal list misses $needle" ;;
  esac
done
(cd "$REPO" && python3 "$REMOVALS" no-such-base >/dev/null 2>&1) && bad "an unknown base succeeded" || ok "an unknown base fails"

printf '\n\033[1mGATE 2 · /product progress block\033[0m\n'
STAGES="$(awk -F'|' 'NF==7 && $2 ~ /^ *[0-9]+ *$/' "$ROOT/.apm/skills/product/SKILL.md" | wc -l | tr -d ' ')"
ALL="$(for i in $(seq 1 "$STAGES"); do printf '%s=missing ' "$i"; done)"
OUT="$(python3 "$PROGRESS" $ALL 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py renders every stage of the SKILL.md map ($STAGES)" || bad "progress.py failed: $OUT"
case "$OUT" in *"done 0 of $STAGES"*) ok "an empty journey counts 0 of $STAGES" ;; *) bad "empty journey summary wrong: $OUT" ;; esac
OUT="$(python3 "$PROGRESS" --name demo --next 3 1=done 2=done 3=missing:'E-1 prepared' 4=partial 5=skipped:'no need' \
  6=missing 7=missing 8=missing 9=missing 10=missing 11=missing 12=missing 13=missing 14=stale 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py accepts states and notes" || bad "progress.py failed: $OUT"
for needle in "done 2 of 13" "1 partial" "1 stale" "1 skipped" "▶3" "E-1 prepared" "6–13"; do
  case "$OUT" in *"$needle"*) ok "block shows '$needle'" ;; *) bad "block misses '$needle': $OUT" ;; esac
done
case "$OUT" in *%*|*" min"*|*" h "*) bad "block shows a percentage or a duration" ;; *) ok "no percentage or duration" ;; esac
python3 "$PROGRESS" 1=done >/dev/null 2>&1 && bad "an incomplete journey succeeded" || ok "an incomplete journey fails"
python3 "$PROGRESS" $ALL 1=done >/dev/null 2>&1 && bad "a repeated stage succeeded" || ok "a repeated stage fails"
python3 "$PROGRESS" 1=maybe >/dev/null 2>&1 && bad "an unknown state succeeded" || ok "an unknown state fails"

printf '\n\033[1mGATE 3 · apm install\033[0m\n'
if ! command -v apm >/dev/null 2>&1; then
  printf '  \033[33m⚠ apm not installed — install gate SKIPPED\033[0m\n'
else
  APP="$WORK/install"; init_repo "$APP"
  if (cd "$APP" && apm install "$ROOT" --target claude >"$WORK/apm.log" 2>&1); then
    ok "apm install succeeds"
    SKILLS="$APP/.claude/skills"
    WANT="$(cd "$ROOT/.apm/skills" && ls -d */ | tr -d / | sort)"
    GOT="$(cd "$SKILLS" 2>/dev/null && ls -d */ | tr -d / | sort)"
    [ -n "$GOT" ] && [ "$GOT" = "$WANT" ] && ok "installs exactly the $(printf '%s\n' "$WANT" | wc -l | tr -d ' ') package skills" \
      || bad "installed skills differ: $(diff <(printf '%s\n' "$WANT") <(printf '%s\n' "$GOT") | tr '\n' ' ')"
    for f in deliver/roles/code-reviewer.md deliver/roles/security-auditor.md deliver/roles/perf-auditor.md \
             deliver/scripts/removals.py product/advisor-contract.md product/scripts/progress.py; do
      [ -f "$SKILLS/$f" ] && ok "installs $f" || bad "install misses $f"
    done
    find "$APP/.claude/agents" -type f -print -quit 2>/dev/null | grep -q . && bad "a live agent was deployed" || ok "no live agent deployed"
    [ ! -e "$APP/.agent-army" ] && ok "no per-repo profile" || bad "install wrote .agent-army"
  else
    bad "apm install failed: $(tail -5 "$WORK/apm.log" | tr '\n' ' ')"
  fi
fi

printf '\n\033[1m%d passed, %d failed\033[0m\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
