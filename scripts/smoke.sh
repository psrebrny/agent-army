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

printf '\n\033[1mGATE 2 · /product map\033[0m\n'
MAP="$ROOT/.apm/skills/product/SKILL.md"
gates(){ # gates <release>: one open gate per stage the SKILL.md map needs before that release
  awk -F'|' -v r="$1" 'NF==7 && $2 ~ /^ *[0-9]+ *$/ {split($6,c,";"); gsub(/^ +| +$/,"",c[1]); gsub(/ /,"",$2); if (c[1]==r) printf "%s=open;waiting ", $2}' "$MAP"
}
NEXT='6=detail S-5;next on the roadmap;docs/product/spec.md'
for r in "first use" "other users" selling; do
  [ -n "$(gates "$r")" ] && OUT="$(python3 "$PROGRESS" --next "$NEXT" --before "$r" $(gates "$r") 2>&1)" \
    && ok "progress.py draws every gate the map needs before $r" || bad "gates before $r failed: $OUT"
done
OUT="$(python3 "$PROGRESS" --name demo --now '7=W-3 a user can print;in progress;docs/product/spec.md' --next "$NEXT" \
  --next '8=check the new events;before the first read;' --along '4=changes with every slice' \
  --before selling $(gates selling) --before "first use" '4=holds;3 must stories;docs/product/spec.md' \
  '5=stale;A-4 disproved;docs/adr' '6=open;W-3 has no metric;' '7=skipped;built elsewhere;' 2>&1)"; RC=$?
[ "$RC" -eq 0 ] && ok "progress.py accepts work, steps and gate states" || bad "progress.py failed: $OUT"
for needle in "| When | What | Where it stands | Record |" "| Now | W-3 a user can print (7 Build) | in progress |" \
  "| ▶ Next | detail S-5 (6 Delivery plan) |" "| Next | check the new events (8 Measurement) |" \
  "| Along the way | 4 MVP scope |" "| Before first use | 4 MVP scope | holds: 3 must stories |" "stale: A-4 disproved"; do
  case "$OUT" in *"$needle"*) ok "map shows '$needle'" ;; *) bad "map misses '$needle': $OUT" ;; esac
done
case "$OUT" in *"Before first use"*"Before selling"*) ok "releases come in order" ;; *) bad "releases out of order: $OUT" ;; esac
case "$OUT" in *%*|*" of 14"*|*" min"*) bad "map shows a count, percentage or duration" ;; *) ok "no count, percentage or duration" ;; esac
rejects(){ # rejects <label> <args...>: progress.py must fail with its own message, not a traceback
  local label="$1" out; shift
  if out="$(python3 "$PROGRESS" "$@" 2>&1)"; then bad "$label succeeded"
  else case "$out" in "progress.py: "*) ok "$label fails" ;; *) bad "$label crashed: $out" ;; esac; fi
}
rejects "a release without all its gates" --next "$NEXT" --before "first use" '4=open;x'
rejects "a map without a next step" --before selling $(gates selling)
rejects "a map without a release" --next "$NEXT"
rejects "an unknown release" --next "$NEXT" --before someday '4=open;x'
rejects "a repeated gate" --next "$NEXT" --before selling $(gates selling) '2=open;x'
rejects "an unknown gate state" --next "$NEXT" --before selling $(gates selling) '4=done;x'
rejects "a gate that holds without evidence" --next "$NEXT" --before selling $(gates selling) '4=holds'
rejects "an unknown stage" --next '99=x' --before selling $(gates selling)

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
             deliver/references/query-tests.md deliver/scripts/removals.py product/advisor-contract.md \
             product/milestone-review.md product/scripts/progress.py; do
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

mutate "a shipped ADR status field for what is built fails" 'an ADR never says what is built' \
  "printf 'Implementation: done (PR 1)\n' >> advisor-contract.md"
mutate "a design doc skeleton without Done when fails" 'design doc sections' \
  "sed -i.bak '/^## Done when/d' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"
mutate "deliver without the folders rule fails" 'deliver lost a rule on layout' \
  "sed -i.bak '/^   - \*\*Folders\.\*\*/d' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"
mutate "deliver allowed to merge over an open question fails" 'deliver lost a rule on open questions' \
  "sed -i.bak 's/Never merge until it is answered/Merge when asked/' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"
mutate "deliver allowed to commit without a yes fails" 'commit approval)' \
  "sed -i.bak 's/Nothing is committed, pushed/Nothing is pushed/' ../deliver/SKILL.md && rm ../deliver/SKILL.md.bak"

printf '\n\033[1m%d passed, %d failed\033[0m\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
