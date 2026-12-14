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

printf '\n\033[1mGATE 2 · /product journey table\033[0m\n'
STAGES="$(awk -F'|' 'NF==7 && $2 ~ /^ *[0-9]+ *$/' "$ROOT/.apm/skills/product/SKILL.md" | wc -l | tr -d ' ')"
ALL="$(for i in $(seq 1 "$STAGES"); do printf '%s=missing;;;waiting ' "$i"; done)"
OUT="$(python3 "$PROGRESS" $ALL 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py renders every stage of the SKILL.md map ($STAGES)" || bad "progress.py failed: $OUT"
case "$OUT" in *"| 1–$STAGES |"*) ok "an untouched journey is one merged row" ;; *) bad "untouched journey not merged: $OUT" ;; esac
OUT="$(python3 "$PROGRESS" --name demo --next 3 --changed 1 '1=done;05.12.2026;brief written;;docs/product/brief.md' \
  2=done '3=missing;;;E-1 prepared, not run' '4=partial;01.12.2026;3 must stories;acceptance for S-3;docs/product/spec.md' \
  '5=skipped;;;skipped: no need' $(for i in $(seq 6 13); do printf '%s=missing;;;waiting ' "$i"; done) \
  '14=stale;02.12.2026;actuals read;A-4 disproved;docs/product/business-case.md' 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py accepts states, dates and phrases" || bad "progress.py failed: $OUT"
for needle in "| Last move | What moved | What is missing | Record |" "↑ 05.12.2026" "| 01.12.2026 |" "▶ 3" \
  "E-1 prepared, not run" "| 6–13 |" "docs/product/spec.md"; do
  case "$OUT" in *"$needle"*) ok "table shows '$needle'" ;; *) bad "table misses '$needle': $OUT" ;; esac
done
case "$OUT" in *%*|*"done 2 of"*|*" min"*|*" h "*) bad "table shows a count, percentage or duration" ;; *) ok "no completion count, percentage or duration" ;; esac
python3 "$PROGRESS" '1=done;;;;' >/dev/null 2>&1 && bad "an incomplete journey succeeded" || ok "an incomplete journey fails"
python3 "$PROGRESS" $ALL '1=missing;;;x' >/dev/null 2>&1 && bad "a repeated stage succeeded" || ok "a repeated stage fails"
OUT="$(python3 "$PROGRESS" $ALL --task 'W-2;in progress;a user can print;ADR-003' --task 'W-5;ready;fix margin;-' 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py draws a task table" || bad "task table failed: $OUT"
for needle in "| Task | Outcome | Status | Decision |" "| W-5 | fix margin | ready | — |" "| W-2 | a user can print | in progress | ADR-003 |"; do
  case "$OUT" in *"$needle"*) ok "tasks show '$needle'" ;; *) bad "tasks miss '$needle': $OUT" ;; esac
done
case "$OUT" in *"| W-5 "*"| W-2 "*) ok "tasks are grouped by status" ;; *) bad "tasks not ordered by status: $OUT" ;; esac
python3 "$PROGRESS" $ALL --task 'W-2;doing;x;-' >/dev/null 2>&1 && bad "an unknown task status succeeded" || ok "an unknown task status fails"
python3 "$PROGRESS" $ALL --task 'W-2;ready;x;-' --task 'W-2;ready;y;-' >/dev/null 2>&1 && bad "a repeated task succeeded" || ok "a repeated task fails"
python3 "$PROGRESS" '1=maybe;;;x' >/dev/null 2>&1 && bad "an unknown state succeeded" || ok "an unknown state fails"
REST="$(for i in $(seq 2 "$STAGES"); do printf '%s=missing;;;waiting ' "$i"; done)"
python3 "$PROGRESS" '1=done;2026-12-08' $REST >/dev/null 2>&1 && bad "a date not in DD.MM.YYYY succeeded" || ok "a date not in DD.MM.YYYY fails"
python3 "$PROGRESS" '1=done;;;something' $REST >/dev/null 2>&1 && bad "a done stage with something missing succeeded" || ok "a done stage with something missing fails"
python3 "$PROGRESS" 1=partial $REST >/dev/null 2>&1 && bad "a partial stage without what is missing succeeded" || ok "a partial stage must say what is missing"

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
    # ADR-007: the stages ship inside product/references/, with their own files.
    WANT_REFS="$(cd "$ROOT/.apm/skills/product/references" && find . -type f | sort)"
    GOT_REFS="$(cd "$SKILLS/product/references" 2>/dev/null && find . -type f | sort)"
    [ -n "$GOT_REFS" ] && [ "$GOT_REFS" = "$WANT_REFS" ] \
      && ok "installs all $(printf '%s\n' "$WANT_REFS" | wc -l | tr -d ' ') stage files under product/references" \
      || bad "installed stage files differ: $(diff <(printf '%s\n' "$WANT_REFS") <(printf '%s\n' "$GOT_REFS") | tr '\n' ' ')"
    find "$APP/.claude/agents" -type f -print -quit 2>/dev/null | grep -q . && bad "a live agent was deployed" || ok "no live agent deployed"
    [ ! -e "$APP/.agent-army" ] && ok "no per-repo profile" || bad "install wrote .agent-army"
  else
    bad "apm install failed: $(tail -5 "$WORK/apm.log" | tr '\n' ' ')"
  fi
fi

printf '\n\033[1mGATE 4 · a skill removed from the package leaves the install on update\033[0m\n'
if ! command -v apm >/dev/null 2>&1; then
  printf '  \033[33m⚠ apm not installed — update gate SKIPPED\033[0m\n'
else
  # ADR-007 removed 15 skill folders; an update must not leave them behind. Simulate with a copy of
  # the package that first ships an extra skill, then drops it.
  PKG="$WORK/pkg"; init_repo "$PKG"
  cp -R "$ROOT/.apm" "$ROOT/apm.yml" "$PKG/"
  mkdir -p "$PKG/.apm/skills/retired-skill"
  printf -- '---\nname: retired-skill\ndescription: "gone in the next version"\n---\n# retired\n' > "$PKG/.apm/skills/retired-skill/SKILL.md"
  (cd "$PKG" && git add -A && git commit -qm old)
  APP2="$WORK/update"; init_repo "$APP2"
  if (cd "$APP2" && apm install "$PKG" --target claude >"$WORK/apm-old.log" 2>&1) && [ -d "$APP2/.claude/skills/retired-skill" ]; then
    rm -rf "$PKG/.apm/skills/retired-skill"
    (cd "$PKG" && git add -A && git commit -qm new)
    if (cd "$APP2" && apm update >"$WORK/apm-up.log" 2>&1 && apm install --target claude >>"$WORK/apm-up.log" 2>&1); then
      [ ! -e "$APP2/.claude/skills/retired-skill" ] && ok "update removes a skill the package no longer ships" \
        || bad "update left .claude/skills/retired-skill behind"
    else
      bad "apm update failed: $(tail -5 "$WORK/apm-up.log" | tr '\n' ' ')"
    fi
  else
    bad "installing the old package copy failed: $(tail -5 "$WORK/apm-old.log" | tr '\n' ' ')"
  fi
fi

printf '\n\033[1mGATE 5 · check.sh catches a broken /product layout (ADR-007)\033[0m\n'
# Each case breaks a copy of this repository in one way and expects check.sh to fail with a named reason.
mutate(){ # mutate <label> <expected text in the failure> <shell snippet run inside the copy's product/>
  local label="$1" want="$2" snippet="$3" copy="$WORK/mutant" out
  rm -rf "$copy" && cp -R "$ROOT" "$copy"
  (cd "$copy/.apm/skills/product" && eval "$snippet")
  out="$(bash "$copy/scripts/check.sh" --skills 2>&1)"
  if [ $? -ne 0 ] && printf '%s' "$out" | grep -qF -- "$want"; then ok "$label"; else bad "$label: check.sh did not fail with \"$want\""; fi
}
mutate "a stage missing from the router fails" '"## Stages" routes' \
  "sed -i.bak '/^| \\[ux-review\\]/d' SKILL.md && rm SKILL.md.bak"
mutate "a router link to the wrong file fails" 'legal-review links to references/launch-readiness.md' \
  "sed -i.bak 's#\\[legal-review\\](references/legal-review.md)#[legal-review](references/launch-readiness.md)#' SKILL.md && rm SKILL.md.bak"
mutate "a missing stage file fails" 'legal-review: product/references/legal-review.md is missing' \
  "rm references/legal-review.md"
mutate "a stage file with frontmatter fails" 'a stage file has no frontmatter' \
  "printf -- '---\nname: x\n---\n' | cat - references/product-spec.md > t && mv t references/product-spec.md"
mutate "the old cross-folder contract pointer fails" 'does not point at ../advisor-contract.md' \
  "sed -i.bak 's#\`../advisor-contract.md\`#\`../product/advisor-contract.md\`#' references/go-to-market.md && rm references/go-to-market.md.bak"
mutate "a product description over 1024 chars fails" 'over the 1024-char skill limit' \
  "python3 -c \"import re;p='SKILL.md';s=open(p).read();open(p,'w').write(s.replace('description: \\\"','description: \\\"'+'x'*1100,1))\""
mutate "a stage's own file the stage never names fails" 'references/business-case/extra.md is never named' \
  "printf 'x\n' > references/business-case/extra.md"
mutate "a stage named as a slash command fails" 'a /product stage since 0.14.0' \
  "printf 'Run \`/validate-product\` next.\n' >> references/product-spec.md"
mutate "a read path to a removed stage skill fails" "a stage runs from product/references/<stage>.md" \
  "printf 'Then read \`../ux-review/SKILL.md\`.\n' >> SKILL.md"
mutate "a sub-file pointing at SKILL.md rules fails" "inside /product, SKILL.md is the navigator" \
  "printf '\`SKILL.md\` rules 1–3 apply.\n' >> references/business-case/actuals.md"
mutate "a stage shipped again as its own skill fails" 'registry vs .apm/skills dirs' \
  "mkdir ../validate-product && printf -- '---\nname: validate-product\ndescription: \"x\"\n---\n' > ../validate-product/SKILL.md"

mutate "a design doc skeleton without Done when fails" 'design doc sections' \
  "sed -i.bak '/^## Done when/d' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"
mutate "deliver without the folders rule fails" 'deliver lost a rule on layout' \
  "sed -i.bak '/^   - \*\*Folders\.\*\*/d' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"
mutate "deliver allowed to commit without a yes fails" 'commit approval)' \
  "sed -i.bak 's/Nothing is committed, pushed/Nothing is pushed/' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"

printf '\n\033[1m%d passed, %d failed\033[0m\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
