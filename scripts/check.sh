#!/usr/bin/env bash
# check.sh — "unit tests" for the Agent Army package. Deterministic, zero-LLM.
# Validate ONE piece or everything:
#   scripts/check.sh                 # all agents + all skills + package
#   scripts/check.sh code-reviewer   # just the reviewer
#   scripts/check.sh auditor         # several agents (substring match on name)
#   scripts/check.sh --skills        # just the skills
#   scripts/check.sh --pack          # also run `apm pack`/dry-run if apm is installed
#
# Exit non-zero if any FAIL. Warnings (⚠) don't fail the run.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$ROOT/.apm/skills"
AGENTS_DIR="$SKILLS_DIR/deliver/roles"
# The skill registry: check_package_rules keeps these equal to the skill dirs and command wrappers.
CORE_SKILLS="deliver"

# bash 3.2 (macOS) cannot parse a quoted heredoc inside "$(...)" when its body holds backticks or
# unbalanced quotes, so Python blocks run through this helper: the heredoc feeds the function's stdin,
# stdout lands in PY_OUT, and the exit status is returned. --merge also captures stderr.
py_capture() {
  local merge=0 tmp rc
  if [ "${1:-}" = --merge ]; then merge=1; shift; fi
  tmp="$(mktemp)"
  if [ "$merge" = 1 ]; then python3 - "$@" >"$tmp" 2>&1; else python3 - "$@" >"$tmp"; fi
  rc=$?
  PY_OUT="$(cat "$tmp")"; rm -f "$tmp"
  return $rc
}

PASS=0; FAIL=0; WARN=0
ok(){ printf '  \033[32m✓\033[0m %s\n' "$1"; PASS=$((PASS+1)); }
bad(){ printf '  \033[31m✗ %s\033[0m\n' "$1"; FAIL=$((FAIL+1)); }
warn(){ printf '  \033[33m⚠ %s\033[0m\n' "$1"; WARN=$((WARN+1)); }

# --- frontmatter helpers (python3 for real YAML; bash fallback) -------------
frontmatter() { # prints the YAML between the first two --- lines
  awk 'NR==1&&$0!="---"{exit} NR==1{next} $0=="---"{exit} {print}' "$1"
}
yaml_key() { # yaml_key <file> <key>  -> value or empty
  frontmatter "$1" | awk -v k="$2" -F': *' '$1==k{sub(/^[^:]*: */,""); print; exit}'
}

check_agent() {
  local f="$1" name base
  base="$(basename "$f" .md)"
  printf '\n\033[1m• agent: %s\033[0m\n' "$base"

  # 1. frontmatter parses + has name/description; model is optional and target-routed when present
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$f" <<'PY' >/dev/null 2>&1 && ok "frontmatter is valid YAML" || bad "frontmatter is NOT valid YAML"
import sys,yaml
t=open(sys.argv[1]).read().split('---',2)
yaml.safe_load(t[1])
PY
  fi
  name="$(yaml_key "$f" name)"
  [ -n "$name" ] && ok "has name: $name" || bad "missing 'name:' in frontmatter"
  [ "$name" = "$base" ] || warn "name ('$name') != filename ('$base')"
  [ -n "$(yaml_key "$f" description)" ] && ok "has description" || bad "missing 'description:'"
  [ -n "$(yaml_key "$f" model)" ] && ok "has target-routed or user-selected 'model:' field" || ok "model inherits tool/session configuration"

  # 2. cross-tool safety: a bare string 'tools:' field breaks OpenCode.
  if frontmatter "$f" | grep -q '^tools: *[A-Za-z]'; then bad "has a string 'tools:' field — breaks OpenCode"
  else ok "no string 'tools:' field (cross-tool safe)"; fi

  # 3. required docs/role-standard.md sections (lenient: concept, not exact heading)
  grep -qiE '## .*(Role|Purpose|Objective)' "$f" && ok "Role/Purpose/Objective" || bad "missing Role/Purpose/Objective section"
  grep -qiE 'Principles|Core Principles|Rules' "$f" && ok "Principles/Rules" || bad "missing Principles/Rules"
  grep -qiE '## .*Workflow'              "$f" && ok "Workflow"            || warn "no Workflow section"
  grep -qiE '## .*Output'                "$f" && ok "Output section"      || bad "missing Output section"
  grep -qiE 'Edge cases'                 "$f" && ok "Edge cases"          || warn "no Edge cases section"

  # 4. >=2 prompt examples
  if grep -q '<prompt_examples>' "$f"; then
    local n; n="$(grep -cE '(\*\*EX |^EX [0-9])' "$f")"
    [ "$n" -ge 2 ] && ok "$n prompt examples (>=2)" || bad "only $n prompt example(s) (need >=2)"
  else bad "no <prompt_examples> block"; fi

  # 5. Output section embeds a fenced skeleton (no external template files anymore)
  if awk '
      /^## /   { inout = ($0 ~ /[Oo]utput/) ? 1 : 0 }
      inout && /^```/ { found=1 }
      END { exit(found?0:1) }
    ' "$f"; then ok "Output embeds a fenced skeleton"
  else bad "Output section has no embedded skeleton (fenced block)"; fi

  # 6. every report/artifact has the common handoff contract. It gives the
  # orchestrator a stable, compact surface even though the body of each role's
  # report remains role-specific.
  if grep -q '^## Handoff' "$f"; then
    local handoff_missing="" field
    for field in STATUS VERIFIED ASSUMPTIONS OUT_OF_SCOPE OPEN_QUESTIONS; do
      grep -q "\*\*$field:\*\*" "$f" || handoff_missing="$handoff_missing $field"
    done
    [ -z "$handoff_missing" ] && ok "Handoff has all required fields" || bad "Handoff missing:$handoff_missing"
  else
    bad "missing Handoff section"
  fi

  # 7. workflow guarantees have one owning role each.
  if [ "$name" = "code-reviewer" ]; then
    if grep -q 'FRESH-EYES ISOLATION' "$f" \
      && grep -q 'Do not open or accept implementation/tester reports' "$f" \
      && grep -q 'Diff-Only Review' "$f"; then
      ok "reviewer clean-packet isolation is explicit"
    else
      bad "reviewer missing clean-packet isolation"
    fi
    local missing="" principle
    for principle in 'SIMPLICITY' 'SECURITY' 'REPOSITORY CONVENTIONS' 'REPEATED CODE' 'DATA ACCESS' 'REMOVAL CHECK' 'UI SEMANTICS'; do
      grep -q "^- \*\*$principle\*\*" "$f" || missing="$missing [$principle]"
    done
    [ -z "$missing" ] && ok "reviewer keeps simplicity, security, conventions, repeated code, data access, removal and UI checks" || bad "reviewer lost:$missing"
    # The two checks the 2026-11 experiments showed a pipeline missing (ADR-003).
    if grep -q 'PUBLIC API COMPATIBILITY' "$f" && grep -q 'PLACES AND SCOPE' "$f" && grep -q '`Decisions`' "$f"; then
      ok "reviewer checks public API compatibility and scope against the design doc"
    else
      bad "reviewer lost the public API or places/scope check"
    fi
  fi
}

check_skill() {
  local d="$1" f="$d/SKILL.md" base; base="$(basename "$d")"
  printf '\n\033[1m• skill: %s\033[0m\n' "$base"
  [ -f "$f" ] && ok "SKILL.md present" || { bad "no SKILL.md"; return; }
  [ -n "$(yaml_key "$f" name)" ] && ok "has name" || bad "missing 'name:'"
  [ -n "$(yaml_key "$f" description)" ] && ok "has description" || bad "missing 'description:'"
  if [ "$base" = "deliver" ]; then
    if grep -q 'git rev-parse --show-toplevel' "$f" \
      && grep -q 'design-docs/<slug>.md' "$f" \
      && grep -q 'wait for one reply' "$f" \
      && grep -q 'never quote the conversation' "$f" \
      && grep -q 'covers the whole task, every part included' "$f" \
      && grep -q 'fails without the change' "$f" \
      && grep -q 'fresh context' "$f" \
      && grep -q 'scripts/removals.py' "$f" \
      && grep -q 'Never pass your own reasoning' "$f" \
      && grep -q '`delivered (evidence)`' "$f" \
      && grep -q '`Proposed`' "$f" \
      && grep -q 'Never mark one `Accepted` yourself' "$f" \
      && grep -q 'Loop breaker' "$f" \
      && grep -q 'Nothing is committed, pushed, opened as a PR or merged without' "$f"; then
      ok "deliver: one plan check, regression tests, one fresh review, records, resume, no commit without a yes"
    else
      bad "deliver missing a lite-flow rule (plan check, tests, fresh review, records, loop breaker or commit approval)"
    fi
    # 0.18.0-0.19.0: what real work items showed too late (maintainer feedback).
    if grep -q 'what each layer may import' "$f" \
      && grep -q '^   - \*\*Simplest first\.\*\*' "$f" \
      && grep -q '^   - \*\*Folders\.\*\*' "$f" \
      && grep -q 'places worth a human look, as many as' "$f" \
      && grep -q 'every record that says what comes next' "$f" \
      && grep -q 'Lead with' "$f" && grep -q "the change's data flow" "$f" \
      && grep -q 'A task is one branch and one PR' "$f" \
      && grep -q 'git switch --no-track' "$f" \
      && grep -q 'built-in `code-review`' "$f" \
      && grep -q 'Never assume `/product` ran' "$f" \
      && grep -q 'never print a whole record' "$f" \
      && grep -q 'while `Records` is' "$f" \
      && grep -q '   - a story `S-n`: build its open work item' "$f" \
      && grep -q 'ID and status of every story' "$f" \
      && grep -q 'hard to undo (data, privacy, architecture)' "$f"; then
      ok "deliver: layout at the plan check, simplest first, files by topic, data-flow report, one PR, own branch, records kept fresh, read by ID, written by a subagent, stories by ID and kept current, ADRs only for what is hard to undo"
    else
      bad "deliver lost a rule on layout, simplicity, folders, the data-flow report, one PR per task, the branch upstream, code-review, record freshness or reading, stories or ADR scope"
    fi
    # 0.23.0: questions, audits and tests the maintainer had to ask for by hand.
    if grep -q 'A general yes does not answer it' "$f" \
      && grep -q 'Never merge until it is answered' "$f" \
      && grep -q "The user's PR comments" "$f" \
      && grep -q 'The change itself decides on the' "$f" \
      && grep -q '^   - \*\*New pattern\.\*\*' "$f" \
      && grep -q 'find the closest existing' "$f" \
      && grep -q 'see it fail' "$f"; then
      ok "deliver: open questions before commit and merge, auditors by what the change touches, a new pattern shown once, closest existing code, tests seen failing"
    else
      bad "deliver lost a rule on open questions, PR comments, auditors, new patterns, repeated code or tests seen failing"
    fi
  fi
}

# /deliver's design doc and the review roster agree with each other.
# This checks structure and synchronization, not whether an LLM follows the instructions.
check_deliver_contract() {
  if py_capture --merge "$ROOT" <<'PY_CONTRACT'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1]); skills = root / '.apm/skills'
deliver = (skills / 'deliver/SKILL.md').read_text()
agents = skills / 'deliver/roles'
try:
    skeleton = re.search(r'## Design doc skeleton\n\n```md\n(.*?)```', deliver, re.S)
    assert skeleton, 'deliver has no design doc skeleton'
    body = skeleton.group(1)
    fields = re.findall(r'^- \*\*(.+?):\*\*', body, re.M)
    sections = re.findall(r'^## (.+)$', body, re.M)
    assert fields == ['Work item', 'Base', 'Next', 'Records', 'Models'], f'design doc header fields: {fields}'
    assert sections == ['Goal', 'Done when', 'Out of scope', 'Places', 'Decisions', 'Tests', 'Review'], f'design doc sections: {sections}'
    prose_raw = deliver.split('## Design doc skeleton')[0]
    for name in sections + ['Next', 'Base', 'Records']:
        assert f'`{name}`' in prose_raw, f'rules never name design doc field `{name}`'
    assert '# ADR-NNN' not in deliver, 'deliver embeds an ADR template; point at the advisor contract'
    assert 'advisor-contract.md' in deliver, 'deliver does not point at the advisor contract for records'
    rules = re.search(r'<rules>(.*?)</rules>', deliver, re.S)
    assert rules and len(re.findall(r'^\d+\. ', rules.group(1), re.M)) <= 12, 'deliver needs <rules> with at most 12 rules'
    shipped = sorted(f.stem for f in agents.glob('*.md'))
    assert shipped == ['code-reviewer', 'perf-auditor', 'security-auditor'], f'review roles: {shipped}'
    for role in shipped:
        assert f'roles/{role}.md' in deliver, f'deliver never names roles/{role}.md'
    for role in shipped:
        text = (agents / f'{role}.md').read_text()
        assert 'design doc' in text and '`/deliver` section' not in text, f'{role} does not take the design doc packet'
except (AssertionError, IndexError, KeyError, ValueError) as exc:
    print(f'deliver contract: {exc}')
    sys.exit(1)
PY_CONTRACT
  then
    ok "design doc skeleton and rules agree; deliver names all three review roles"
  else
    bad "$PY_OUT"
  fi
}

# The /product skill: the navigator plus 15 stages, each in product/references/<stage>.md (ADR-007).
# They share one contract; every stage must exist, be routed in product/SKILL.md "## Stages" and
# match the files in product/references/ both ways.
PRODUCT_STAGES="product-strategy product-red-team market-research business-case validate-product \
product-spec solution-architecture delivery-plan go-to-market positioning-offer first-customers \
product-metrics ux-review legal-review launch-readiness"

# One shared advisor contract lives in product/advisor-contract.md. The navigator and every stage file
# point at it by relative path,
# names its stage, and embeds no copy; the stores.json example parses, never allows `delete`, and
# its data sources allow only `read`.
# Size is printed for information only (D17).
check_advisor_contract() {
  local out rc
  py_capture --merge "$SKILLS_DIR" $PRODUCT_STAGES <<'PY_ADVISOR'
import json, pathlib, re, sys
skills = pathlib.Path(sys.argv[1]); stages_ids = sys.argv[2:]
contract = skills / 'product' / 'advisor-contract.md'
def stage_file(name):
    return skills / 'product' / 'SKILL.md' if name == 'product' else skills / 'product' / 'references' / f'{name}.md'
def pointer(name):
    return 'advisor-contract.md' if name == 'product' else '../advisor-contract.md'
product = stages_ids + ['product']
errors, count = [], 0
if not contract.is_file():
    errors.append('product/advisor-contract.md is missing')
else:
    ref = contract.read_text()
    tags = re.findall(r'<!-- (advisor-contract:v\d+) -->', ref)
    if len(tags) != 1 or f'<!-- /{tags[0]} -->' not in ref:
        errors.append('advisor-contract.md needs exactly one opening and one closing advisor-contract:vN tag')
    print(f'SIZE {ref.count(chr(10))} lines, ~{len(ref) // 4} tokens')
    for section in ('<objective>', '<rules>', '<output_format>', '<escalation>'):
        if section not in ref:
            errors.append(f'advisor-contract.md has no {section} section')
    rules = re.search(r'<rules>(.*?)</rules>', ref, re.S)
    if rules and len(re.findall(r'^\d+\. ', rules.group(1), re.M)) > 12:
        errors.append('advisor-contract.md has more than 12 rules')
    stores = [f for f in re.findall(r'```json\n(.*?)```', ref, re.S) if '"types"' in f]
    if not stores:
        errors.append('contract has no ```json stores.json example')
    for raw in stores:
        try:
            doc = json.loads(raw)
        except ValueError as exc:
            errors.append(f'stores.json example does not parse: {exc}')
            continue
        if doc.get('version') != 1 or not isinstance(doc.get('types'), dict):
            errors.append('stores.json example needs "version": 1 and a "types" object')
            continue
        for t, b in doc['types'].items():
            if 'delete' in b.get('allowed', []):
                errors.append(f'stores.json example allows delete for {t}')
        for s, b in doc.get('sources', {}).items():
            if b.get('allowed') != ['read']:
                errors.append(f'stores.json example data source {s} must allow only read')
for name in product:
    f = stage_file(name)
    if not f.is_file():
        errors.append(f'{name}: {f.relative_to(skills)} is missing')
        continue
    count += 1
    text = f.read_text()
    if f'`{pointer(name)}`' not in text:
        errors.append(f'{name}: does not point at {pointer(name)}')
    if name != 'product' and text.startswith('---'):
        errors.append(f'{name}: a stage file has no frontmatter; only product/SKILL.md is a skill')
    if re.search(r'<!-- advisor-contract:v\d+ -->', text):
        errors.append(f'{name}: embeds a copy of the contract; point at the shared file instead')
    if not re.search(r'Your stage: (\d+|all)', text):
        errors.append(f'{name}: names no stage ("Your stage: N")')
    rules = re.search(r'<rules>(.*?)</rules>', text, re.S)
    if not rules:
        errors.append(f'{name}: no <rules> section')
    elif len(re.findall(r'^\d+\. ', rules.group(1), re.M)) > 12:
        errors.append(f'{name}: more than 12 rules')
    if '<objective>' not in text:
        errors.append(f'{name}: no <objective> section')
# Stages: product/SKILL.md owns the map. The contract's stage list, every stage file's "Your stage",
# the Stages router's numbers and the catalog's stage table must name the same numbered stages, so a
# new stage cannot reach one copy only (stage numbers are stable IDs that skip records cite).
def stage_rows(text, width):
    rows = []
    for line in text.splitlines():
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if line.startswith('| ') and len(cells) == width and cells[0].isdigit():
            rows.append(cells)
    return rows
nav = skills / 'product' / 'SKILL.md'
if nav.is_file():
    navt = nav.read_text()
    stage_map = stage_rows(navt, 5)
    stages = {int(r[0]): r[1] for r in stage_map}
    if sorted(stages) != list(range(1, len(stages) + 1)):
        errors.append(f'product/SKILL.md stage map is not numbered 1..N: {sorted(stages)}')
    if contract.is_file():
        m = re.search(r'\*\*Stages\*\*[^:]*:\s*(.*?)\.\n', contract.read_text(), re.S)
        listed = {int(n): ' '.join(s.split()) for n, s in re.findall(r'(\d+) ([^·]+)', m.group(1))} if m else {}
        if listed != stages:
            errors.append('advisor-contract.md stage list differs from the product/SKILL.md stage map')
    for name in product:
        f = stage_file(name)
        m = re.search(r'Your stage: ([^.\n]*)', f.read_text()) if f.is_file() else None
        if m and not m.group(1).startswith('all'):
            unknown = [n for n in re.findall(r'\d+', m.group(1)) if int(n) not in stages]
            if unknown:
                errors.append(f'{name}: names stage {", ".join(unknown)}, which the stage map does not have')
    # Stage router: the "## Stages" table names every stage id once, and references/ holds exactly those.
    sec = re.search(r'^## Stages\n(.*?)(?=^## )', navt, re.S | re.M)
    rows = re.findall(r'^\| \[([a-z-]+)\]\(([^)]+)\) \| ([^|]*) \|', sec.group(1), re.M) if sec else []
    routed = [i for i, _, _ in rows]
    covered = set()
    for i, link, nums in rows:
        if link != f'references/{i}.md':
            errors.append(f'product/SKILL.md "## Stages": {i} links to {link}, expected references/{i}.md')
        listed = {int(n) for n in re.findall(r'\d+', nums)}
        if not listed or listed - set(stages):
            errors.append(f'product/SKILL.md "## Stages": {i} lists stages {sorted(listed)}, not in the map')
        covered |= listed
    # every stage but 7 (built with /deliver) has at least one stage file
    if stages and set(stages) - {7} - covered:
        errors.append(f'product/SKILL.md "## Stages": no stage file for stage {sorted(set(stages) - {7} - covered)}')
    if sorted(routed) != sorted(stages_ids):
        errors.append(f'product/SKILL.md "## Stages" routes {sorted(routed)}, expected {sorted(stages_ids)}')
    files = sorted(p.stem for p in (skills / 'product' / 'references').glob('*.md'))
    if files != sorted(stages_ids):
        errors.append(f'product/references/*.md are {files}, expected the {len(stages_ids)} stages')
    catalog = skills.parent / 'README.md'
    if catalog.is_file() and [r[:2] for r in stage_rows(catalog.read_text(), 4)] != [r[:2] for r in stage_map]:
        errors.append('.apm/README.md stage table numbers or names differ from the product/SKILL.md stage map')
for e in errors:
    print(e)
print(f'COUNT {count}')
sys.exit(1 if errors else 0)
PY_ADVISOR
  rc=$?; out="$PY_OUT"
  if [ "$rc" -eq 0 ]; then
    ok "advisor contract shared by the navigator and $(( ${out##*COUNT } - 1 )) stage files (pointer, stage, objective, ≤ 12 rules, routed)"
    case "$out" in *SIZE*) local size="${out#*SIZE }"; printf '    contract file: %s\n' "${size%%$'\n'*}" ;; esac
  else
    while IFS= read -r line; do
      case "$line" in COUNT*|SIZE*) ;; *) bad "$line" ;; esac
    done <<<"$out"
  fi
}

# The interaction-pace:v1 paragraph lives in the advisor contract. Any other shipped file that copies it
# must match the contract's copy.
check_interaction_pace() {
  local out rc
  py_capture --merge "$ROOT" <<'PY_PACE'
import pathlib, sys
root = pathlib.Path(sys.argv[1])
OPEN, CLOSE = '<!-- interaction-pace:v1 -->', '<!-- /interaction-pace:v1 -->'
files = ['.apm/skills/product/advisor-contract.md', '.apm/skills/deliver/SKILL.md']
copies, errors = {}, []
for rel in files:
    p = root / rel
    if not p.is_file() or OPEN not in p.read_text():
        continue
    t = p.read_text()
    if t.count(OPEN) != 1 or t.count(CLOSE) != 1 or t.index(CLOSE) < t.index(OPEN):
        errors.append(f'{rel}: needs exactly one opening and one closing interaction-pace:v1 tag')
        continue
    copies[rel] = t[t.index(OPEN):t.index(CLOSE)]
ref = copies.get(files[0])
if ref is None:
    errors.append('the advisor contract has no interaction-pace:v1 block')
for rel, c in copies.items():
    if ref is not None and c != ref:
        errors.append(f'{rel}: interaction-pace:v1 differs from the advisor contract')
for e in errors:
    print(e)
print(f'COUNT {len(copies)}')
sys.exit(1 if errors else 0)
PY_PACE
  rc=$?; out="$PY_OUT"
  if [ "$rc" -eq 0 ]; then
    ok "interaction-pace:v1 identical in ${out##*COUNT } present copies"
  else
    while IFS= read -r line; do
      case "$line" in COUNT*) ;; *) bad "$line" ;; esac
    done <<<"$out"
  fi
}

# One ADR dialect per target repo: the advisor contract owns the only ADR template; /deliver and every
# other shipped file point at it instead of carrying a copy.
check_adr_parity() {
  local out rc
  py_capture --merge "$ROOT" <<'PY_ADR'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1]); skills = root / '.apm/skills'
owner = skills / 'product/advisor-contract.md'
errors = []
for f in sorted(skills.rglob('*.md')):
    n = len([b for b in re.findall(r'```md\n(.*?)```', f.read_text(), re.S) if b.startswith('# ADR-NNN')])
    if f == owner and n != 1:
        errors.append(f'{f.relative_to(root)}: needs exactly one ```md ADR-NNN template')
    elif f != owner and n:
        errors.append(f'{f.relative_to(root)}: carries an ADR template copy; point at product/advisor-contract.md')
for e in errors:
    print(e)
sys.exit(1 if errors else 0)
PY_ADR
  rc=$?; out="$PY_OUT"
  if [ "$rc" -eq 0 ]; then
    ok "one ADR template, in the advisor contract"
  else
    while IFS= read -r line; do bad "$line"; done <<<"$out"
  fi
}

# Repo records stay findable: docs/adr/README.md lists every ADR (each file has a Status line, ADR-009), and
# docs/product/README.md links every file and folder in docs/product (experiments and archive included).
check_record_indexes() {
  local out rc
  py_capture --merge "$ROOT" <<'PY_IDX'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1]); errors = []
adr = root / 'docs/adr'; idx = adr / 'README.md'
if adr.is_dir():
    text = idx.read_text() if idx.exists() else ''
    if not text:
        errors.append('docs/adr/README.md (ADR index) is missing')
    for f in sorted(adr.glob('[0-9][0-9][0-9]-*.md')):
        body = f.read_text()
        m = re.search(r'^- Status: (.+)$', body, re.M)
        if not m:
            errors.append(f'{f.relative_to(root)}: no "- Status:" line')
        if f'({f.name})' not in text:
            errors.append(f'docs/adr/README.md: no row for {f.name}')
prod = root / 'docs/product'; pidx = prod / 'README.md'
if prod.is_dir():
    text = pidx.read_text() if pidx.exists() else ''
    if not text:
        errors.append('docs/product/README.md (records index) is missing')
    entries = [p for p in prod.iterdir() if p.name != 'README.md' and p.name not in ('experiments', 'archive', 'data')
               and not p.name.startswith('.')]
    entries += [p for sub in ('experiments', 'archive') if (prod / sub).is_dir() for p in (prod / sub).iterdir()
                if not p.name.startswith('.')]
    for p in sorted(entries):
        rel = p.relative_to(prod).as_posix()
        if f'({rel}' not in text:
            errors.append(f'docs/product/README.md: {rel} is not listed')
        if p.parent.name == 'experiments' and p.is_dir():
            readme = p / 'README.md'
            if not readme.exists() or not re.search(r'^Status: ', readme.read_text(), re.M):
                errors.append(f'docs/product/{rel}/README.md: needs a "Status:" line')
for e in errors:
    print(e)
sys.exit(1 if errors else 0)
PY_IDX
  rc=$?; out="$PY_OUT"
  if [ "$rc" -eq 0 ]; then
    ok "ADR and product-record indexes match the files"
  else
    while IFS= read -r line; do bad "$line"; done <<<"$out"
  fi
}

# Package rules (PR 7, Task 7.2). Each rule prints one ok/bad/warn line:
# (a) registry: CORE_SKILLS + product == .apm/skills dirs == .apm/commands wrappers, each wrapper
#     pointing at .agents/skills/<name>/SKILL.md;
# (b) no third-party install guidance (npx skills, /plugin install, apm install of another package);
# (c) every .apm/SOURCES.md row names repo, file, a 7+ hex commit and a license;
# (d) every skill description stays within the 1024-char skill limit;
# (e) relative links in .apm/README.md, every SKILL.md and the stage files resolve.
check_package_rules() {
  local out line
  py_capture --merge "$ROOT" "$CORE_SKILLS" product <<'PY_PACKAGE'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1]); core = sys.argv[2].split(); product = sys.argv[3:]
apm = root / '.apm'

def emit(kind, msg):
    print(f'{kind}\t{msg}')

# (a) registry agreement
listed = core + product
registry = set(listed)
dirs = {d.name for d in (apm / 'skills').iterdir() if (d / 'SKILL.md').is_file()}
wrappers = {f.stem for f in (apm / 'commands').glob('*.md')}
errors = []
if len(registry) != len(listed):
    errors.append('the registry has duplicates')
for label, other in (('.apm/skills dirs', dirs), ('.apm/commands wrappers', wrappers)):
    if other != registry:
        errors.append(f'registry vs {label}: missing {sorted(registry - other)}, extra {sorted(other - registry)}')
for name in sorted(wrappers):
    if f'.agents/skills/{name}/SKILL.md' not in (apm / 'commands' / f'{name}.md').read_text():
        errors.append(f'wrapper {name}.md does not point at .agents/skills/{name}/SKILL.md')
if errors:
    emit('BAD', 'registry: ' + '; '.join(errors))
else:
    emit('OK', f'registry: {len(registry)} skills = dirs = wrappers, each wrapper points at its skill')

# (b) no third-party install guidance
own = 'psrebrny/agent-army'
files = [f for f in apm.rglob('*') if f.is_file() and f.suffix in {'.md', '.py', '.yml', '.yaml', '.json', '.sh'}]
files.append(root / 'README.md')
hits = []
for f in files:
    for no, text in enumerate(f.read_text(errors='ignore').splitlines(), 1):
        where = f'{f.relative_to(root)}:{no}'
        if (re.search(r'npx\s+skills\b', text) or re.search(r'/plugin\s+(install|marketplace\s+add)\b', text)
                or re.search(r'claude\s+plugin\s+(install|marketplace)\b', text)):
            hits.append(where)
        for span in re.findall(r'apm\s+install\b([^`"\'\n]*)', text):
            for token in span.split():
                if token.startswith(('-', '.', '/', '$', '<')):
                    continue  # flags, local paths and placeholders are not packages
                token = token.split('#')[0]
                if '://' in token or token.startswith('git@'):
                    # https://, ssh://, git+https:// and git@host: forms all name owner/repo; only
                    # github.com can be this package, so any other host counts as foreign.
                    host = re.match(r'^(?:[A-Za-z+]+://(?:[^@/]+@)?|git@)([^/:]+)', token)
                    pkg = re.sub(r'\.git$', '', re.sub(r'^([A-Za-z+]+://([^@/]+@)?[^/]+/|git@[^:]+:)', '', token))
                    if host and host.group(1).lower() != 'github.com':
                        pkg = f'{host.group(1)}/{pkg}'
                else:
                    pkg = token.split('@')[0]
                if re.fullmatch(r'[A-Za-z0-9_][\w.-]*/[\w./-]+', pkg) and (pkg != own and not pkg.startswith(own + '/') or '..' in pkg.split('/')):
                    hits.append(f'{where} ({pkg})')
if hits:
    emit('BAD', 'third-party install guidance: ' + ', '.join(hits))
else:
    emit('OK', f'no third-party install guidance (only apm install {own})')

# (c) SOURCES.md rows
sources = apm / 'SOURCES.md'
bad_rows, rows = [], 0
if not sources.is_file():
    bad_rows.append('.apm/SOURCES.md missing')
else:
    lines = sources.read_text().splitlines()
    table = [l for l in lines if l.startswith('|')]
    for line in table[2:]:
        rows += 1
        cells = [c.strip() for c in line.strip('|').split('|')]
        parts = re.findall(r'`([^`]+)`', cells[1]) if len(cells) > 2 else []
        license_ok = len(cells) > 2 and cells[2] not in {'', '-', '?'}
        ok = (len(parts) == 3 and re.fullmatch(r'[\w.-]+/[\w.-]+', parts[0])
              and parts[1] and re.fullmatch(r'[0-9a-f]{7,40}', parts[2]) and license_ok)
        if not ok:
            bad_rows.append(f'row {rows}: {cells[0][:50] if cells else line[:50]}')
    if rows == 0:
        bad_rows.append('no attribution rows')
if bad_rows:
    emit('BAD', 'SOURCES.md rows need repo · file · commit (7+ hex) and a license: ' + '; '.join(bad_rows))
else:
    emit('OK', f'SOURCES.md: {rows} rows with repo, file, commit and license')

def frontmatter(path):
    m = re.match(r'---\n(.*?)\n---', path.read_text(), re.S)
    return m.group(1) if m else ''

def description(path):
    # Parse the frontmatter as YAML so block scalars (`description: >-`) are measured whole.
    try:
        import yaml
        data = yaml.safe_load(frontmatter(path)) or {}
        return str(data.get('description') or '').strip()
    except Exception:
        # Without PyYAML: a block scalar (`>-`, `|`) continues on the indented lines below.
        lines = frontmatter(path).splitlines()
        for i, line in enumerate(lines):
            m = re.match(r'description:\s*(.*)$', line)
            if not m:
                continue
            value = m.group(1).strip()
            if re.fullmatch(r'[>|][+-]?', value):
                body = []
                for nxt in lines[i + 1:]:
                    if nxt and not nxt[0].isspace():
                        break
                    body.append(nxt.strip())
                return ' '.join(b for b in body if b)
            return value.strip('"\'')
        return ''

# (d) description length
for name in sorted(registry):
    f = apm / 'skills' / name / 'SKILL.md'
    desc = description(f) if f.is_file() else ''
    if len(desc) > 1024:
        emit('BAD', f'{name} description is {len(desc)} chars, over the 1024-char skill limit')
    else:
        emit('OK', f'{name} description is {len(desc)} chars (limit 1024)')

# (e) relative links resolve (every skill)
broken, checked = [], 0
pdir = apm / 'skills' / 'product'
docs = [apm / 'README.md', pdir / 'advisor-contract.md'] + sorted((apm / 'skills').glob('*/SKILL.md')) + sorted((apm / 'skills').glob('*/references/**/*.md'))
for f in docs:
    if not f.is_file():
        continue
    text = re.sub(r'```.*?```', '', f.read_text(), flags=re.S)
    for target in re.findall(r'\]\(([^)\s]+)(?:\s+"[^"]*")?\)', text):
        if re.match(r'[a-z][a-z0-9+.-]*:', target) or target.startswith('#'):
            continue
        checked += 1
        path = target.split('#')[0]
        if not (f.parent / path).exists():
            broken.append(f'{f.relative_to(root)} -> {target}')
if broken:
    emit('BAD', 'broken relative links: ' + ', '.join(broken))
else:
    emit('OK', f'relative links resolve ({checked} in .apm/README.md, SKILL.md and reference files)')

PY_PACKAGE
  out="$PY_OUT"
  while IFS=$'\t' read -r kind line; do
    case "$kind" in
      OK) ok "$line" ;;
      BAD) bad "$line" ;;
      WARN) warn "$line" ;;
      INFO) printf '    %s\n' "$line" ;;
      *) [ -n "$kind$line" ] && bad "package rules: $kind $line" ;;
    esac
  done <<<"$out"
}

# Contract hygiene (AGENTS.md "Changing a contract"). Each rule prints one ok/bad/warn line:
# (a) the package version in apm.yml is readable;
# (b) a branch that changes shipped content (.apm/skills) carries a version above its base's;
# (c) retired wording appears in no shipped contract (only a migration note may name it);
# (d) a skill's reference/script/role files and the paths its SKILL.md names match both ways;
# (e) helper scripts compile and removals.py runs.
check_contract_hygiene() {
  local out kind line
  py_capture --merge "$ROOT" <<'PY_HYGIENE'
import pathlib, re, subprocess, sys
root = pathlib.Path(sys.argv[1]); skills = root / '.apm/skills'
def emit(kind, msg): print(f'{kind}\t{msg}')
def git(*a):
    r = subprocess.run(['git', '-C', str(root), *a], capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else None

# (a) one version, in apm.yml
def version(text):
    m = re.search(r'^version: (\d+\.\d+\.\d+)$', text or '', re.M)
    return m.group(1) if m else None
ver = version((root / 'apm.yml').read_text())
emit('OK' if ver else 'BAD', f'package version {ver} (apm.yml)' if ver else 'apm.yml has no X.Y.Z version')

# (b) shipped change => bumped version
base = None
for ref in ('origin/main', 'main'):
    base = git('merge-base', 'HEAD', ref)
    if base:
        break
if not base:
    emit('WARN', 'no main branch to compare the version with; skipped the bump check')
else:
    changed = subprocess.run(['git', '-C', str(root), 'diff', '--quiet', base, '--', '.apm/skills'], capture_output=True).returncode != 0
    old_ver = version(git('show', f'{base}:apm.yml'))
    key = lambda v: tuple(int(x) for x in re.findall(r'\d+', v or ''))
    if not changed:
        emit('OK', 'no shipped content changed since main; no version bump needed')
    elif old_ver and key(ver) <= key(old_ver):
        emit('BAD', f'.apm/skills changed since main but the version is still {ver} (main: {old_ver}); bump it, or installed repos keep the old contracts')
    else:
        emit('OK', f'shipped content changed and the version moved {old_ver} -> {ver}')

# (c) retired wording
RETIRED = {
    'never runs other skills': '/product runs a stage\'s skill on the user\'s go (ADR-005, 0.12.0)',
    'never starts another skill': '/product runs a stage\'s skill on the user\'s go (ADR-005, 0.12.0)',
    'none runs another': '/product runs a stage\'s skill on the user\'s go (ADR-005, 0.12.0)',
    'starts that plan': 'accepting a task no longer starts the next one (handoff, 0.9.1)',
    'RED acceptance': 'removed checkpoint (folded into task plan)',
    'baseline acceptance': 'removed checkpoint',
    'implementation acceptance': 'removed checkpoint',
    'both review': 'audits are selected by risk; say "the selected audits"',
    'both audits': 'audits are selected by risk; say "the selected audits"',
    'both required reviews': 'audits are selected by risk',
    'Last confirmed action': 'removed Planning Session field',
    'before writing ANY plan file': 'save the planning checkpoint before the first question',
    '**Interactive** details the next task only': 'depth follows the saved policy, including user overrides',
    'Interactive details only the next task': 'depth follows the saved policy, including user overrides',
    'each PR\'s status in one line': 'delivery must not overwrite the planning milestone ledger',
    'Save the provisional progress estimate, milestone headlines and what ends planning in `Progress`':
        'planning now has a milestone ledger and a separate finish condition',
    'Deferred ideas': 'side ideas go to the manifest Out of scope',
    'Last manual configuration': 'merged into the Routing line',
    'risk reversal only if the user confirm': 'policy confirmation belongs to positioning-offer rule 5',
    '/ship': 'renamed to /deliver in 0.9.0 (Claude Code has a native /ship)',
    '**Execution Profile:**': 'a task has one Bottleneck line since 0.9.0',
    '**Run Configuration:**': 'the model is recorded in the Routing line since 0.9.0',
    'Bottleneck rationale': 'rationale and trigger share the one Bottleneck line',
    'Verification Command': 'the task field is `Verify`',
    '**What changes:**': 'PR For you uses What you will see at the end',
    '**Full scope:**': 'PR end states and the manifest index own the scope',
    'Agent Execution Guidelines': 'shared rules live in the manifest Execution rules',
    # 0.10.0 (ADR-003): the planning/TDD pipeline and its vocabulary are retired.
    '`architect`': 'role retired in 0.10.0; /deliver writes the design doc itself',
    '`tester`': 'role retired in 0.10.0; /deliver writes the regression tests',
    '`coder`': 'role retired in 0.10.0',
    '`docs-writer`': 'role retired in 0.10.0; /deliver updates the records',
    'planning-analyst': 'role retired in 0.10.0',
    'plan-reviewer': 'role retired in 0.10.0',
    '/new-agent': 'skill retired in 0.10.0; a recurring need is a rule in AGENTS.md or a skill',
    'Interaction Card': 'one plan check replaces the cards (0.10.0)',
    'Task Roadmap': 'the design doc Places list replaces it (0.10.0)',
    '00_CORE_MANIFEST': 'blueprints are read once on migration (0.10.0)',
    'ARCHITECTURAL_ALIGNMENT_NEEDED': 'the reviewer returns NEEDS_DECISION (0.10.0)',
    'Micro-Blueprint': 'the reviewer gives a Repair Plan (0.10.0)',
    '/bootstrap': 'skill retired in 0.10.0; /deliver needs no setup',
    '../bootstrap': 'skill retired in 0.10.0',
    'army.py': 'use `git rev-parse --show-toplevel` (0.10.0)',
    'runtime.py': 'repos keep their own hooks and CI (0.10.0)',
    '.agent-army/config.json': 'commands come from the repo (0.10.0)',
    '.agent-army/agents': 'no local role overrides; a review rule goes in AGENTS.md (0.10.0)',
    'existing agent': 'no roles to extend (0.10.0): AGENTS.md, a repo control or a skill',
    'existing-agent': 'no roles to extend (0.10.0): AGENTS.md, a repo control or a skill',
    'agent team': 'no agent team since 0.10.0',
    'external/disabled': 'bootstrap ownership modes are retired (0.10.0)',
    '[PR.task]': 'blueprint report paths are retired (0.10.0)',
    '_STANDARD': 'the role standard is docs/role-standard.md, not shipped (0.10.0)',
    # 0.11.0 (ADR-004): /adapt-army and /new-skill are removed.
    '/adapt-army': 'skill removed in 0.11.0; fix a skill or AGENTS.md directly (ADR-004)',
    '/new-skill': 'skill removed in 0.11.0; write a skill directly (ADR-004)',
    'Army Improvement Proposal': 'went with /adapt-army in 0.11.0',
    'state.json': 'only /adapt-army used it; removed in 0.11.0',
    # 0.14.0 (ADR-007): the 15 advisors are stages inside /product, not skills.
    '17 skills': 'the package installs 2 skills since 0.14.0 (ADR-007)',
    'sixteen product skills': 'one product skill with 15 stages since 0.14.0 (ADR-007)',
    "stage's skill": 'a stage runs from product/references/<stage>.md since 0.14.0 (ADR-007)',
    '../product/advisor-contract.md': 'stage files point at ../advisor-contract.md since 0.14.0 (ADR-007)',
    **{f'`/{s}': 'a /product stage since 0.14.0, not a slash command (ADR-007)' for s in (
        'product-strategy', 'product-red-team', 'market-research', 'business-case', 'validate-product',
        'product-spec', 'solution-architecture', 'delivery-plan', 'go-to-market', 'positioning-offer',
        'first-customers', 'product-metrics', 'ux-review', 'legal-review', 'launch-readiness')},
    **{f'../{s}/SKILL.md': 'a stage runs from product/references/<stage>.md since 0.14.0 (ADR-007)' for s in (
        'product-strategy', 'product-red-team', 'market-research', 'business-case', 'validate-product',
        'product-spec', 'solution-architecture', 'delivery-plan', 'go-to-market', 'positioning-offer',
        'first-customers', 'product-metrics', 'ux-review', 'legal-review', 'launch-readiness')},
    '`SKILL.md` rule': 'inside /product, SKILL.md is the navigator; name the stage file (ADR-007)',
    'journey bar': '/product shows a journey table with last moves, not a completion bar (0.14.1)',
    'Do not analyse the': 'a claim about what is built is checked in the code (advisor-contract:v4)',
    'then one milestone per turn': 'only the next milestone is detailed (0.15.0)',
    'W-1 skeleton plus slices': 'only the next milestone is detailed (0.15.0)',
    # 0.16.0 (ADR-008): no stops after the plan check, a design doc without a conversation log.
    '`Decisions` verbatim': 'Decisions holds current rules with reasons, never quotes (0.16.0)',
    'decisions verbatim': 'Decisions holds current rules with reasons, never quotes (0.16.0)',
    'records verbatim': 'Decisions holds current rules with reasons, never quotes (0.16.0)',
    'ask before starting the next item': 'a milestone goes straight to the next plan check (0.16.0)',
    'asks before the next': 'a milestone goes straight to the next plan check (0.16.0)',
    'one question about skills or budget': 'the layer list comes first, with the skills question (0.15.0)',
    # 0.17.0 (ADR-008): learning is outside the package.
    'socrates': 'skill removed in 0.17.0; teaching is not part of the package (ADR-008)',
    'nauka': '/deliver has no learning switch since 0.17.0 (ADR-008)',
    'installs 3 skills': 'the package installs 2 skills since 0.17.0 (ADR-008)',
    'The three skills': 'the package installs 2 skills since 0.17.0 (ADR-008)',
    # 0.18.0 (ADR-008): no commit without the user's yes.
    'allows local Conventional Commits': '/deliver commits only on a yes (0.18.0)',
    'commits locally': '/deliver commits only on a yes (0.18.0)',
    'local commits': '/deliver commits only on a yes (0.18.0)',
    'only planned pause': 'two planned pauses: the plan check and the yes to commit (0.18.0)',
    # 0.18.3: suggest a fresh session at a stage boundary, not when it feels long.
    'session grows long': '/clear at a stage boundary, after its record is written (0.18.3)',
    # 0.19.0: one PR per task, built in parts; the ADR index holds no status.
    '## PR <n>': 'a task is one PR; a large one is built in `## Part <n>` sections (0.19.0)',
    'every PR included': 'a task is one PR; a large one is built in parts (0.19.0)',
    'multi-PR': 'a task is one PR; a large one is built in parts (0.19.0)',
    'Several PRs': 'a task is one PR; a large one is built in parts (0.19.0)',
    'ADR index row': 'the ADR index lists only ADR and decision (0.19.0)',
    'decision | status | implementation': 'the ADR index lists only ADR and decision (0.19.0)',
    # 0.22.0 (ADR-009): one product file, a roadmap instead of stages to finish, fewer ADRs.
    '-stage journey': '/product shows a movable roadmap, not a journey to finish (0.22.0)',
    '-stage map': '/product shows a movable roadmap, not a journey to finish (0.22.0)',
    'every stage is `missing`': 'gates hold, are open, stale or skipped (0.22.0)',
    'Demand validated': 'stage names no longer say "done" (0.22.0)',
    'MVP scoped': 'stage names no longer say "done" (0.22.0)',
    'Architecture decided': 'stage names no longer say "done" (0.22.0)',
    'Delivery planned': 'stage names no longer say "done" (0.22.0)',
    'Measurement verified': 'stage names no longer say "done" (0.22.0)',
    'docs/product/delivery-plan.md': 'the roadmap lives in spec.md, work items in work-items.md or a tracker (0.22.0)',
    'docs/product/journey.md': 'the navigator state lives in .agent-army/journey.md (0.22.0)',
    'Implementation: done': 'an ADR never says what is built (0.22.0)',
    'Implementation: not started': 'an ADR never says what is built (0.22.0)',
    'Change log': 'the roadmap keeps no change log; git does (0.22.0)',
    'Imported must-haves ·': 'imported must-haves live in their stories (0.22.0)',
    # 0.23.0: the change decides on the auditors; an idea is a story, never a note elsewhere.
    'auditors on request': 'the change decides on the auditors (0.23.0)',
    'Only when the user asks or the design doc names': 'the change decides on the auditors (0.23.0)',
    'DATA-DRIVEN ROUTING': 'shipped text stays general; DATA-DRIVEN DISPATCH (0.23.1)',
    'an idea the user wants noted': 'every product idea is a draft story in spec.md (0.23.0)',
    'An idea the user asks to': 'every product idea is a draft story in spec.md (0.23.0)',
}
# The migration notes that tell users about a rename or retirement may name the old wording.
DELIVER = {skills / 'deliver/SKILL.md'}
PHRASE_OK = {phrase: DELIVER for phrase in ('00_CORE_MANIFEST', '.agent-army/agents', '../product/advisor-contract.md',
                                            '## PR <n>')}
PRODUCT = skills / 'product'
PHRASE_OK['docs/product/delivery-plan.md'] = PHRASE_OK['docs/product/journey.md'] = {
    PRODUCT / 'SKILL.md', PRODUCT / 'advisor-contract.md', PRODUCT / 'references/delivery-plan.md',
    PRODUCT / 'references/delivery-plan/old-layout.md'}
apm = root / '.apm'
contracts = list(skills.rglob('*.md')) + list((apm / 'commands').glob('*.md')) + [apm / 'README.md']
hits = []
for p in contracts:
    for n, line in enumerate(p.read_text().splitlines(), 1):
        for phrase, why in RETIRED.items():
            if phrase in line and p not in PHRASE_OK.get(phrase, ()):
                hits.append(f'{p.relative_to(root)}:{n} "{phrase}" ({why})')
emit('BAD' if hits else 'OK', 'retired wording still in contracts: ' + '; '.join(hits) if hits else f'no retired wording in {len(contracts)} shipped Markdown files')

# (d) reference files <-> SKILL.md
bad = []
for skill in sorted(d for d in skills.iterdir() if (d / 'SKILL.md').is_file()):
    text = (skill / 'SKILL.md').read_text()
    named = set(re.findall(r'`((?:references|scripts|roles)/[\w./-]+)`', text))
    # product routes its stage files by id in "## Stages" (ADR-007); a stage's own files are named by it.
    sec = re.search(r'^## Stages\n(.*?)(?=^## )', text, re.S | re.M)
    for sid in (re.findall(r'^\| \[([a-z][a-z-]+)\]\(', sec.group(1), re.M) if sec else []):
        named.add(f'references/{sid}.md')
        stage = skill / 'references' / f'{sid}.md'
        sub = skill / 'references' / sid
        stage_text = stage.read_text() if stage.is_file() else ''
        for f in sorted(sub.glob('*')) if sub.is_dir() else []:
            if f'`{sid}/{f.name}`' not in stage_text:
                bad.append(f'{skill.name}: references/{sid}/{f.name} is never named in references/{sid}.md')
    for rel in named:
        if not (skill / rel).is_file():
            bad.append(f'{skill.name}: names missing {rel}')
    for sub in ('references', 'scripts', 'roles'):
        for f in sorted((skill / sub).glob('*')) if (skill / sub).is_dir() else []:
            if f.is_file() and f'{sub}/{f.name}' not in named:
                bad.append(f'{skill.name}: {sub}/{f.name} is never named in SKILL.md')
emit('BAD' if bad else 'OK', '; '.join(bad) if bad else 'every skill reference/script/role file is named by its SKILL.md and exists')

# (e) helper scripts
errs = []
for f in sorted(skills.glob('*/scripts/*.py')):
    try:
        compile(f.read_text(), str(f), 'exec')
    except SyntaxError as e:
        errs.append(f'{f.relative_to(root)}: {e}')
r = subprocess.run([sys.executable, str(skills / 'deliver/scripts/removals.py'), 'HEAD'], cwd=root, capture_output=True, text=True)
if r.returncode != 0 or '# Removals since' not in r.stdout:
    errs.append('deliver/scripts/removals.py HEAD failed: ' + (r.stderr.strip() or r.stdout[:80]))
emit('BAD' if errs else 'OK', '; '.join(errs) if errs else 'skill scripts compile and removals.py runs')
PY_HYGIENE
  out="$PY_OUT"
  while IFS=$'\t' read -r kind line; do
    case "$kind" in
      OK) ok "$line" ;;
      BAD) bad "$line" ;;
      WARN) warn "$line" ;;
      *) [ -n "$kind$line" ] && bad "contract hygiene: $kind $line" ;;
    esac
  done <<<"$out"
}

# --- argument routing -------------------------------------------------------
do_agents=1; do_skills=1; do_pack=0; filters=()
for a in "$@"; do
  case "$a" in
    --skills) do_agents=0 ;;
    --agents) do_skills=0 ;;
    --pack)   do_pack=1 ;;
    -*)       echo "unknown flag: $a"; exit 2 ;;
    *)        filters+=("$a"); do_skills=0 ;;   # a name → focus agents (piece by piece)
  esac
done

match() { # match <name>  against filters (empty filters = all)
  [ ${#filters[@]} -eq 0 ] && return 0
  for x in "${filters[@]}"; do [[ "$1" == *"$x"* ]] && return 0; done
  return 1
}

if [ "$do_agents" = 1 ]; then
  for f in "$AGENTS_DIR"/*.md; do
    agent_name="$(basename "$f" .md)"
    match "$agent_name" && check_agent "$f"
  done
fi
if [ "$do_skills" = 1 ]; then
  for d in "$SKILLS_DIR"/*/; do check_skill "${d%/}"; done
  check_deliver_contract
  printf '\n\033[1m• product skills\033[0m\n'
  check_advisor_contract
  check_interaction_pace
  check_adr_parity
  check_record_indexes
  printf '\n\033[1m• package rules\033[0m\n'
  check_package_rules
  printf '\n\033[1m• contract hygiene\033[0m\n'
  check_contract_hygiene
fi
if [ "$do_pack" = 1 ]; then
  printf '\n\033[1m• package (apm)\033[0m\n'
  if command -v apm >/dev/null 2>&1; then
    (cd "$ROOT" && apm pack >/dev/null 2>&1) && ok "apm pack succeeded" || bad "apm pack failed (run 'apm pack' to see why)"
  else warn "apm not installed — skipping pack/dry-run"; fi
fi

printf '\n\033[1m%d passed, %d failed, %d warnings\033[0m\n' "$PASS" "$FAIL" "$WARN"
[ "$FAIL" -eq 0 ]
