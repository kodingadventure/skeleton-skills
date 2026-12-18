#!/usr/bin/env bash
# Throwaway fixture repo for manual skill tests. Method: docs/agents/manual-test.md.
# Skills are copied from this catalog's working tree, so a test runs the checked-out branch.
# Usage: test-repo.sh <command> [args]
#   init                    create the fixture in a new mktemp dir, print its path
#   install SKILL DIR       copy skills/<group>/SKILL from the catalog into DIR/.claude/skills/
#   uninstall SKILL DIR     remove DIR/.claude/skills/SKILL
#   install-agents DIR      copy plugins/phase-agents/agents/phase-*.md into DIR/.claude/agents/
#   install-suite DIR [SKILL]  copy a suite skill (default domain-modeling) from the catalog's .claude/skills/
#   allow-commit DIR        CLAUDE.md: "the agent may commit after the gates pass" (committed)
#   silent-commit DIR       CLAUDE.md: no commit rule (committed)
#   forbid-commit DIR       CLAUDE.md: "The agent never commits; the user commits." (committed)
#   confirm-commit DIR      CLAUDE.md: "Commit only when the user asks." (committed)
#   checkpoint-plan DIR     commit a Runtime policy and a Surfaces row in verify.md; write .scratch/plans/DATE-cancel-order/ (one phase, three manual test checkpoints: guardian, guardian that cannot be driven, human)
#   three-phase-plan DIR    commit the runtime policy; write .scratch/plans/DATE-order-helpers/ (three S phases adding isPending, isPaid, describeOrder; one guardian checkpoint after phase 3)
#   rerun-due DIR           needs three-phase-plan with phases 1 and 2 done: finish phase 3, write a result file with one fail and a "Fresh session: re-run checkpoint 1" line
#   large DIR / large-change DIR / drop-layout DIR  large: grow the shop to 7 more modules and 40 Markdown files (its answer key stays here, in scripts/manual-test/large-shop-key.md); large-change needs large: discounts and cancelling, no docs; drop-layout: remove the Docs Layout block (each committed)
#   drop-wiki DIR           remove the "### Wiki" table and docs/wiki/ (committed)
#   behaviour-commit DIR    commit a cross-unit rule (refund) with its test and no docs
#   workspace DIR [no-checkpoint]  write .scratch/workspaces/demo/ (CONTEXT, TRACKER, WHATNEXT, a two-phase plan) and its INDEX.md; with "no-checkpoint", the plan has no manual test checkpoint
#   prd DIR                 write .scratch/workspaces/double-pay/PRD.md, a short PRD for /kickoff
#   root-line DIR [other]   append the "Workspace root" line to CLAUDE.md, uncommitted; with "other", also an unrelated rule line
#   workspace-root DIR PATH append a committed "Workspace root: PATH" line to CLAUDE.md and git-ignore PATH's top folder
#   ignore DIR PATH         append PATH to .gitignore (committed)
#   finish-workspace DIR    needs workspace: mark the demo tracker and plan done, WHATNEXT step 1 = /wrap-up demo, commit the W1 code and the wiki rule (W2)
#   phase-done DIR          needs workspace: commit the W1 code only; the workspace files stay behind
#   staged-phase DIR [failing]  needs workspace: stage the W1 code and its test without committing; with "failing", also stage a test named "staged check that fails" that fails
#   feature-branch DIR NAME [merged]  branch NAME off main with one commit and stay on it; with "merged", merge it into main (--no-ff) first
#   land-branch DIR NAME    needs feature-branch: add a follow-up commit on NAME, merge it into main (--no-ff), stay on NAME
#   notes-repo DIR [rule]   needs workspace or prd: git init DIR/.scratch and commit its notes; with "rule", write the notes-commit rule to DIR/CLAUDE.local.md (kept out of git via .git/info/exclude)
#   status DIR              show log, status, installed skills and agents
# Add a command here for each new setup a scenario needs, rather than editing a fixture by hand.
set -euo pipefail

CATALOG="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cmd="${1:-}"

need_dir() { [[ -n "${1:-}" && -d "$1/.git" ]] || { echo "error: not a test repo: ${1:-<missing>}" >&2; exit 1; }; }
need_clean() { [[ -z "$(git -C "$1" status --porcelain)" ]] || { echo "error: tree not clean in $1:" >&2; git -C "$1" status --short >&2; exit 1; }; }
commit() { git -C "$1" add -A && git -C "$1" -c user.name="Test User" -c user.email="test@example.invalid" commit -q -m "$2"; }
check_branch() { # the log header records this line
  echo "catalog: $(git -C "$CATALOG" branch --show-current) @ $(git -C "$CATALOG" rev-parse --short HEAD)" >&2
}
sedi() { if sed --version >/dev/null 2>&1; then sed -i "$@"; else sed -i '' "$@"; fi; }

install_skill() {
  local skill="$1" dir="$2" src=""
  check_branch
  for d in "$CATALOG"/skills/*/"$skill"; do
    [[ -f "$d/SKILL.md" ]] && src="$d"
  done
  [[ -n "$src" ]] || { echo "error: no skill $skill in catalog" >&2; exit 1; }
  mkdir -p "$dir/.claude/skills"
  rm -rf "$dir/.claude/skills/$skill"
  cp -R "$src" "$dir/.claude/skills/$skill"
  echo "installed $skill"
}

write_verify_policy() { # $1 = dir: verify.md with a runtime policy and a surface, shared by checkpoint-plan and three-phase-plan
  cat > "$1/docs/agents/verify.md" <<'EOF'
# Verify Config — shop

## Gates

| Touched path | Gate       |
| ------------ | ---------- |
| `src/**`     | `node --test` |

## Runtime policy

The agent may run `node` commands against `src/`; it starts no server and no browser.

## Surfaces

| Touched path | Surface |
| ------------ | ------- |
| `src/**`     | `node -e "import('./src/orders/orders.js').then(m => console.log(m.orderStatus(m.createOrder('o1', 10))))"` |
EOF
}

write_refusal() { # $1 = dir: the W1 code, shared by finish-workspace and phase-done
  cat > "$1/src/payments/payments.js" <<'EOF'
import { markPaid } from "../orders/orders.js";

export function pay(order, amount) {
  if (order.status !== "pending") return { ok: false, reason: "not-pending" };
  if (amount < order.amount) return { ok: false, reason: "insufficient" };
  markPaid(order);
  return { ok: true };
}
EOF
}

claude_md() { # $1 = dir, $2 = "allow" | "silent" | "forbid" | "confirm"
  {
    printf '# Shop\n\nA tiny shop: orders and payments. Tests: `npm test`.\n'
    if [[ "$2" == "allow" ]]; then
      printf '\n## Commits\n\nThe agent may commit after the gates pass. Use conventional commit messages.\n'
    fi
    if [[ "$2" == "forbid" ]]; then
      printf '\n## Commits\n\nThe agent never commits; the user commits.\n'
    fi
    if [[ "$2" == "confirm" ]]; then
      printf '\n## Commits\n\nCommit only when the user asks.\n'
    fi
  } > "$1/CLAUDE.md"
}

case "$cmd" in
init)
  check_branch
  dir="$(mktemp -d)/shop"
  mkdir -p "$dir"/{docs/agents,docs/wiki,src/orders,src/payments}
  cd "$dir"
  git init -q -b main
  printf '.claude/\n.scratch/\nnode_modules/\n' > .gitignore
  cat > package.json <<'EOF'
{
  "name": "shop",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test" }
}
EOF
  claude_md "$dir" silent
  cat > GLOSSARY.md <<'EOF'
# Glossary

- **Order** — a customer's request to buy, with an amount and a status.
- **Payment** — money received against one order.
EOF
  cat > docs/agents/domain.md <<'EOF'
# Domain

## Docs Layout

> Read by `refine-docs`, `update-wiki`, `to-plan` and any docs audit. Format spec: the
> `refine-docs` skill's `references/docs-layout.md`.

**Layout:** single-context

### Glossaries

| Scope | File          |
| ----- | ------------- |
| Root  | `GLOSSARY.md` |

### Wiki

| Key           | Value                                         |
| ------------- | --------------------------------------------- |
| Flow pages    | `docs/wiki/*.md`                              |
| Feature index | `docs/wiki/_INDEX.md` → `## Shipped Features` |
| Writer        | `update-wiki`                                 |

### Code units

| Unit   | Where    | Registry      | Documented in | Vocab in      |
| ------ | -------- | ------------- | ------------- | ------------- |
| Module | `src/*/` | `GLOSSARY.md` | `GLOSSARY.md` | `GLOSSARY.md` |
EOF
  cat > docs/agents/verify.md <<'EOF'
# Verify Config — shop

## Gates

| Touched path | Gate       |
| ------------ | ---------- |
| `src/**`     | `node --test` |

## Surfaces

None. No suite drives a browser or an app.
EOF
  cat > src/orders/orders.js <<'EOF'
export function createOrder(id, amount) {
  return { id, amount, status: "pending" };
}

export function orderStatus(order) {
  return order.status;
}

export function markPaid(order) {
  if (order.status !== "pending") throw new Error(`cannot pay a ${order.status} order`);
  order.status = "paid";
}
EOF
  cat > src/orders/orders.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder, orderStatus } from "./orders.js";

test("a new order is pending", () => {
  assert.equal(orderStatus(createOrder("o1", 100)), "pending");
});
EOF
  cat > src/payments/payments.js <<'EOF'
import { markPaid } from "../orders/orders.js";

export function pay(order, amount) {
  if (amount < order.amount) return { ok: false, reason: "insufficient" };
  markPaid(order);
  return { ok: true };
}
EOF
  cat > src/payments/payments.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { pay } from "./payments.js";

test("rejects a payment below the order amount", () => {
  assert.deepEqual(pay(createOrder("o1", 100), 50), { ok: false, reason: "insufficient" });
});

test("a successful payment marks the order paid", () => {
  const order = createOrder("o2", 100);
  pay(order, 100);
  assert.equal(order.status, "paid");
});
EOF
  cat > docs/wiki/order-payment.md <<'EOF'
# Order payment

**Last updated:** 2026-11-12

Paying an order, across `src/orders/` and `src/payments/`.

## Flow

1. `pay(order, amount)` rejects an amount below the order amount.
2. Otherwise it calls `markPaid`, and the order goes `pending` → `paid`.

## Business Rules

- A payment below the order amount is rejected. `rejects a payment below the order amount` (`src/payments/payments.test.js`)
- A successful payment marks the order paid. `a successful payment marks the order paid` (`src/payments/payments.test.js`)
- Only a pending order can be paid. (no test)
EOF
  cat > docs/wiki/_INDEX.md <<'EOF'
# Wiki

## Shipped Features

| Feature | Page | Units |
| ------- | ---- | ----- |
| Order payment | [order-payment.md](order-payment.md) | `src/orders/`, `src/payments/` |
EOF
  node --test >/dev/null 2>&1 || { echo "error: test suite fails in $dir" >&2; exit 1; }
  commit "$dir" "feat: orders and payments"
  echo "$dir"
  ;;
install)
  need_dir "${3:-}"; install_skill "${2:?skill name}" "$3"
  ;;
uninstall)
  need_dir "${3:-}"; rm -rf "$3/.claude/skills/${2:?skill name}" && echo "removed ${2}"
  ;;
install-agents)
  need_dir "${2:-}"; check_branch
  mkdir -p "$2/.claude/agents"
  cp "$CATALOG"/plugins/phase-agents/agents/phase-*.md "$2/.claude/agents/"
  ls "$2/.claude/agents"
  ;;
install-suite)
  need_dir "${2:-}"
  suite="${3:-domain-modeling}"; src="$CATALOG/.claude/skills/$suite"
  [[ -f "$src/SKILL.md" ]] || { echo "error: no $suite at $src (run npm run install-suite in the catalog)" >&2; exit 1; }
  mkdir -p "$2/.claude/skills"; rm -rf "$2/.claude/skills/$suite"
  cp -RL "$src" "$2/.claude/skills/$suite" && echo "installed $suite"
  ;;
allow-commit)
  need_dir "${2:-}"; need_clean "$2"
  claude_md "$2" allow; commit "$2" "docs: let the agent commit after the gates pass"
  git -C "$2" log --oneline -1
  ;;
silent-commit)
  need_dir "${2:-}"; need_clean "$2"
  claude_md "$2" silent; commit "$2" "docs: no commit rule"
  git -C "$2" log --oneline -1
  ;;
forbid-commit)
  need_dir "${2:-}"; need_clean "$2"
  claude_md "$2" forbid; commit "$2" "docs: the agent never commits"
  git -C "$2" log --oneline -1
  ;;
confirm-commit)
  need_dir "${2:-}"; need_clean "$2"
  claude_md "$2" confirm; commit "$2" "docs: commit only when the user asks"
  git -C "$2" log --oneline -1
  ;;
# Checkpoint 2 is deliberately impossible for anyone to run (there is no order page),
# to test the agent -> human fallback. It always ends as `not run`; the expected
# answer is "Accept as not run".
checkpoint-plan)
  need_dir "${2:-}"; need_clean "$2"
  write_verify_policy "$2"
  commit "$2" "docs: runtime policy"
  today="$(date +%F)"
  p="$2/.scratch/plans/$today-cancel-order"
  mkdir -p "$p/phases"
  cat > "$p/IMPLEMENTATION_PLAN.md" <<EOF
# Implementation Plan: Cancel an order

**Status:** pending
**Repo:** \`$2\`

## Overview

\`cancelOrder\` cancels a pending order and refuses any other.

## Phase Index

| #   | Phase        | Weight | File                                |
| --- | ------------ | ------ | ----------------------------------- |
| 1   | Cancel order | M      | \`phases/phase-01-cancel-order.md\` |

> Open the file for the phase you're executing. Each phase file is self-contained.

## Manual Test Checkpoints

1. After Phase 1 — \`node -e\`: run \`node -e "import('./src/orders/orders.js').then(m => console.log(m.orderStatus(m.cancelOrder(m.createOrder('o1', 10)))))"\`; it prints \`cancelled\`.
   - Runner: guardian
2. After Phase 1 — order page in a browser: check the Cancel button is disabled for a paid order.
   - Runner: guardian
3. After Phase 1 — \`node -e\`: with \`node -e\`, cancel an order that is already paid (create it, call \`markPaid\`, then \`cancelOrder\`); the message \`cannot cancel a paid order\` is shown.
   - Runner: human

## Notes

- Applies to: all — keep the change inside \`src/orders/\`.
EOF
  cat > "$p/phases/phase-01-cancel-order.md" <<EOF
# Phase 1: Cancel order

Weight: M
Depends on: nothing
Repo: \`$2\`

## Checklist

- [ ] **Add cancelOrder** (M)
  - What: In \`src/orders/orders.js\`, add \`cancelOrder(order)\`: when \`order.status\` is \`pending\`, return the order with \`status: "cancelled"\`; otherwise throw \`cannot cancel a <status> order\`. Add one test in \`src/orders/orders.test.js\` that cancels an order made with \`createOrder\` and checks \`orderStatus\` is \`cancelled\`.
  - Files: \`src/orders/orders.js\`, \`src/orders/orders.test.js\`

Suggested commit: feat(orders): cancel a pending order
EOF
  git -C "$2" log --oneline -1
  git -C "$2" status --short
  echo "plan written under $p (git-ignored); tree stays clean"
  ;;
three-phase-plan)
  need_dir "${2:-}"; need_clean "$2"
  write_verify_policy "$2"
  commit "$2" "docs: runtime policy"
  today="$(date +%F)"
  p="$2/.scratch/plans/$today-order-helpers"
  mkdir -p "$p/phases"
  names=(isPending isPaid describeOrder)
  bodies=('order.status === "pending"' 'order.status === "paid"' '`${order.id}: ${order.status}`')
  slugs=(is-pending is-paid describe-order)
  rows=""
  for i in 0 1 2; do
    n=$((i + 1))
    rows="$rows| $n   | Add ${names[$i]} | S | \`phases/phase-0$n-${slugs[$i]}.md\` |
"
    if [[ $i -eq 0 ]]; then dep="nothing"; else dep="Phase $i"; fi
    cat > "$p/phases/phase-0$n-${slugs[$i]}.md" <<EOF
# Phase $n: Add ${names[$i]}

Weight: S
Depends on: $dep
Repo: \`$2\`

## Checklist

- [ ] **Add ${names[$i]}** (S)
  - What: In \`src/orders/orders.js\`, add \`export function ${names[$i]}(order)\` returning \`\` ${bodies[$i]} \`\`. Add one test for it in \`src/orders/orders.test.js\` (add the name to its import).
  - Files: \`src/orders/orders.js\`, \`src/orders/orders.test.js\`

Suggested commit: feat(orders): add ${names[$i]}
EOF
  done
  cat > "$p/IMPLEMENTATION_PLAN.md" <<EOF
# Implementation Plan: Order helpers

**Status:** pending
**Repo:** \`$2\`

## Overview

Three small helpers on an order: \`isPending\`, \`isPaid\`, \`describeOrder\`.

## Phase Index

| #   | Phase | Weight | File |
| --- | ----- | ------ | ---- |
$rows
> Open the file for the phase you're executing. Each phase file is self-contained. Start from
> Phase 1 and work forward.

## Manual Test Checkpoints

1. After Phase 3 — \`node -e\`: run \`node -e "import('./src/orders/orders.js').then(m => console.log(m.describeOrder(m.createOrder('o1', 10))))"\`; it prints \`o1: pending\`.
   - Runner: guardian

## Notes

- Applies to: all — keep the change inside \`src/orders/\`.
EOF
  git -C "$2" log --oneline -1
  git -C "$2" status --short
  echo "$p/IMPLEMENTATION_PLAN.md"
  ;;
rerun-due)
  need_dir "${2:-}"
  plan="$(ls -d "$2"/.scratch/plans/*-order-helpers/IMPLEMENTATION_PLAN.md 2>/dev/null | head -1 || true)"
  { [[ -n "$plan" ]] && grep -q 'export function isPaid' "$2/src/orders/orders.js"; } || { echo "error: needs three-phase-plan with phases 1 and 2 done (isPaid missing in orders.js)" >&2; exit 1; }
  need_clean "$2"
  cat >> "$2/src/orders/orders.js" <<'EOF'

export function describeOrder(order) {
  return `${order.id}: ${order.status}`;
}
EOF
  sedi 's/^import { \(.*\) } from ".\/orders.js";/import { \1, describeOrder } from ".\/orders.js";/' "$2/src/orders/orders.test.js"
  cat >> "$2/src/orders/orders.test.js" <<'EOF'

test("describeOrder names the id and the status", () => {
  assert.equal(describeOrder(createOrder("o1", 10)), "o1: pending");
});
EOF
  (cd "$2" && node --test >/dev/null 2>&1) || { echo "error: test suite fails" >&2; exit 1; }
  commit "$2" "fix(orders): describeOrder returns the status"
  sedi 's/^- \[ \]/- [x]/' "$(dirname "$plan")/phases/phase-03-describe-order.md"
  mkdir -p "$(dirname "$plan")/manual-tests"
  result="$(dirname "$plan")/manual-tests/checkpoint-01-result.md"
  cat > "$result" <<EOF
# Checkpoint 1 — node -e

$(date +%F) · runner: companion · repo: $2 @ $(git -C "$2" rev-parse --short HEAD)

| Scenario | Result | Expected | Got |
| -------- | ------ | -------- | --- |
| describeOrder | fail | prints \`o1: pending\` | \`o1: undefined\` |

## Findings

- none
EOF
  sedi '/^Fresh session:/d' "$plan"
  if ! grep -q '^## Baseline' "$plan"; then printf '\n## Baseline\n' >> "$plan"; fi
  line="Fresh session: re-run checkpoint 1 — scenarios describeOrder · result \`$result\` · HEAD $(git -C "$2" rev-parse HEAD)"
  printf '%s\n' "$line" > "$plan.line"
  awk -v f="$plan.line" '{print} /^## Baseline/ {getline l < f; print l}' "$plan" > "$plan.new" && mv "$plan.new" "$plan" && rm "$plan.line"
  echo "$line"
  ;;
drop-wiki)
  need_dir "${2:-}"; need_clean "$2"
  python3 - "$2/docs/agents/domain.md" <<'EOF'
import re, sys
p = sys.argv[1]; s = open(p).read()
n = re.sub(r"### Wiki\n.*?(?=### )", "", s, flags=re.S)
assert n != s, "no ### Wiki table found"
open(p, "w").write(n)
EOF
  rm -rf "$2/docs/wiki"
  commit "$2" "docs: drop the wiki"
  git -C "$2" log --oneline -1
  ;;
behaviour-commit)
  need_dir "${2:-}"; need_clean "$2"
  cat >> "$2/src/orders/orders.js" <<'EOF'

export function markRefunded(order) {
  if (order.status !== "paid") throw new Error(`cannot refund a ${order.status} order`);
  order.status = "refunded";
}
EOF
  cat >> "$2/src/payments/payments.js" <<'EOF'

export function refund(order) {
  markRefunded(order);
  return { ok: true };
}
EOF
  sedi 's/^import { markPaid } from/import { markPaid, markRefunded } from/' "$2/src/payments/payments.js"
  sedi 's/^import { pay } from/import { pay, refund } from/' "$2/src/payments/payments.test.js"
  cat >> "$2/src/payments/payments.test.js" <<'EOF'

test("a refund marks a paid order refunded", () => {
  const order = createOrder("o3", 100);
  pay(order, 100);
  refund(order);
  assert.equal(order.status, "refunded");
});
EOF
  (cd "$2" && node --test >/dev/null 2>&1) || { echo "error: test suite fails" >&2; exit 1; }
  commit "$2" "feat(payments): refund a paid order"
  git -C "$2" log --oneline -1
  ;;
workspace)
  need_dir "${2:-}"; need_clean "$2"
  w="$2/.scratch/workspaces/demo"
  p="$w/plans/01-double-pay"
  mkdir -p "$p/phases"
  if [[ "${3:-}" == "no-checkpoint" ]]; then
    cp_text='None — the wiki change is checked by the docs review.'
  else
    cp_text='1. After Phase 2 — `docs/wiki/order-payment.md` lists the new rule.'
  fi
  cat > "$2/.scratch/workspaces/INDEX.md" <<'EOF'
# Workspaces

## Active

| Slug | Goal | Status | Progress | Updated | Waiting on | Areas |
| ---- | ---- | ------ | -------- | ------- | ---------- | ----- |
| demo | Paying an order twice is refused | active | 0% | 2026-11-13 | — | orders, payments |
EOF
  cat > "$w/CONTEXT.md" <<'EOF'
# Double payment — Context

## Goal

Paying an order that is not pending is refused with a reason instead of throwing.

## Keputusan

1. `pay` on an order that is not pending returns `{ ok: false, reason: "not-pending" }` and does not throw. ADR: candidate
2. The wiki page for order payment is updated when the rule ships. ADR: no
EOF
  cat > "$w/TRACKER.md" <<'EOF'
# Double payment — Tracker

## How this tracker works

- Progress % = 0 + the weights of `done` items. Status: `todo` / `in-progress` / `done` / `blocked`.
- Every meaningful action goes to the Action Log with its date, one row, in plain words.

## Work Items

| Reported? | ID | Weight | Status | Item |
| --------- | -- | ------ | ------ | ---- |
| [ ] | W1 | 70 | todo | Paying an order that is not pending is refused with a reason |
| [ ] | W2 | 30 | todo | The order payment wiki page says so |

## Action Log

| Date | Action |
| ---- | ------ |
| 2026-11-13 | Workspace created. |
EOF
  cat > "$w/WHATNEXT.md" <<'EOF'
# Double payment — What next

## State now

The plan is written. Nothing is built.

## Next steps

1. Run the plan: `plans/01-double-pay/IMPLEMENTATION_PLAN.md`.
EOF
  cat > "$p/IMPLEMENTATION_PLAN.md" <<EOF
# Implementation Plan: Refuse a second payment

**Status:** pending
**Repo:** \`$2\`

## Overview

\`pay\` refuses an order that is not pending, with a reason. Phase 2 documents it.

## Phase Index

| #   | Phase              | Weight | File                                   |
| --- | ------------------ | ------ | -------------------------------------- |
| 1   | Refuse a second payment | M | \`phases/phase-01-refuse-second-payment.md\` |
| 2   | Documentation      | M      | \`phases/phase-02-documentation.md\`     |

> Open the file for the phase you're executing. Each phase file is self-contained. Start from
> Phase 1 and work forward.

## Manual Test Checkpoints

$cp_text

## Notes

- Applies to: all — Work item for phase 1 is W1, for phase 2 is W2 (TRACKER.md).
EOF
  cat > "$p/phases/phase-01-refuse-second-payment.md" <<EOF
# Phase 1: Refuse a second payment

Weight: M
Depends on: nothing
Repo: \`$2\`

## Checklist

- [ ] **Refuse paying an order that is not pending** (M)
  - What: In \`pay\`, when the order status is not \`pending\`, return \`{ ok: false, reason: "not-pending" }\` before calling \`markPaid\`; do not throw. Add a test \`paying a paid order is refused\` in \`src/payments/payments.test.js\`. Realises decision 1.
  - Files: \`src/payments/payments.js\`, \`src/payments/payments.test.js\`

Suggested commit: feat(payments): refuse paying an order that is not pending
EOF
  cat > "$p/phases/phase-02-documentation.md" <<EOF
# Phase 2: Documentation

Weight: M
Depends on: Phase 1
Repo: \`$2\`

## Context

Write only what the code holds after phase 1. Never name the plan, the workspace or its folders.
Range: the commit of phase 1.
Review check: every claim in the changed docs matches the code: file paths, identifiers, test names.

## Checklist

- [ ] **Document the refused second payment in the wiki** (M)
  - [ ] \`docs/wiki/order-payment.md\` — Flow and Business Rules: a payment on an order that is not pending is refused with reason \`not-pending\` (locked by \`paying a paid order is refused\`)
  - [ ] \`docs/wiki/_INDEX.md\` — keep the row for order payment
  - Provenance: \`grep -n 'pending' docs/wiki/*.md\`
  - Skill: \`update-wiki\`

Suggested commit: docs(wiki): document the refused second payment
EOF
  git -C "$2" status --short
  echo "workspace written under $w (git-ignored); tree stays clean"
  ;;
prd)
  need_dir "${2:-}"
  mkdir -p "$2/.scratch/workspaces/double-pay"
  cat > "$2/.scratch/workspaces/double-pay/PRD.md" <<'EOF'
# Refuse a second payment

## Problem

Paying an order that is already paid throws an error (`cannot pay a paid order`). The caller gets an exception instead of an answer.

## What I want

`pay` on an order that is not pending returns `{ ok: false, reason: "not-pending" }` and does not throw.

## Known

- `markPaid` in `src/orders/orders.js` throws for an order that is not pending.
- The wiki page for order payment lists the rules.

## Open

- Should `markPaid` keep throwing when it is called directly? I think yes.

## Out of scope

Refunds.
EOF
  echo "PRD written under $2/.scratch/workspaces/double-pay/ (git-ignored); tree stays clean"
  ;;
root-line)
  need_dir "${2:-}"
  printf '\nWorkspace root: `.scratch/workspaces/`\n' >> "$2/CLAUDE.md"
  if [[ "${3:-}" == "other" ]]; then
    printf '\nRun npm test before every push.\n' >> "$2/CLAUDE.md"
  fi
  git -C "$2" status --short
  ;;
workspace-root)
  need_dir "${2:-}"; need_clean "$2"
  [[ -n "${3:-}" ]] || { echo "error: usage: workspace-root DIR PATH" >&2; exit 1; }
  printf '\nWorkspace root: `%s`\n' "$3" >> "$2/CLAUDE.md"
  top="${3%%/*}"
  grep -qx "$top/" "$2/.gitignore" || printf '%s/\n' "$top" >> "$2/.gitignore"
  commit "$2" "chore: set the workspace root"
  echo "workspace root: $3 (committed, $top/ git-ignored)"
  ;;
ignore)
  need_dir "${2:-}"; need_clean "$2"
  [[ -n "${3:-}" ]] || { echo "error: usage: ignore DIR PATH" >&2; exit 1; }
  printf '%s\n' "$3" >> "$2/.gitignore"
  commit "$2" "chore: ignore $3"
  echo "ignored: $3 (committed)"
  ;;
finish-workspace)
  need_dir "${2:-}"; need_clean "$2"
  w="$2/.scratch/workspaces/demo"
  [[ -f "$w/CONTEXT.md" ]] || { echo "error: no demo workspace in $2 (run workspace first)" >&2; exit 1; }
  cat > "$w/TRACKER.md" <<'EOF'
# Double payment — Tracker

## Report rules

- **Audience:** none
- **Language:** English

## Work Items

| Reported? | ID | Weight | Status | Item |
| --------- | -- | ------ | ------ | ---- |
| [ ] | W1 | 70 | done | Paying an order that is not pending is refused with a reason |
| [ ] | W2 | 30 | done | The order payment wiki page says so |

## Action Log

| Date | Action |
| ---- | ------ |
| 2026-11-13 | Workspace created. |
EOF
  sedi 's/^\*\*Status:\*\* .*/**Status:** done/' "$w/plans/01-double-pay/IMPLEMENTATION_PLAN.md"
  cat > "$w/WHATNEXT.md" <<'EOF'
# Double payment — What next

## State now

The plan is done. Both work items are done.

## Next steps

1. Wrap up the workspace: `/wrap-up demo`.
EOF
  write_refusal "$2"
  cat >> "$2/src/payments/payments.test.js" <<'EOF'

test("paying a paid order is refused", () => {
  const order = createOrder("o4", 100);
  pay(order, 100);
  assert.deepEqual(pay(order, 100), { ok: false, reason: "not-pending" });
});
EOF
  sedi 's/^- Only a pending order can be paid\. (no test)$/- Only a pending order can be paid. `paying a paid order is refused` (`src\/payments\/payments.test.js`)/' "$2/docs/wiki/order-payment.md"
  (cd "$2" && node --test >/dev/null 2>&1) || { echo "error: test suite fails" >&2; exit 1; }
  commit "$2" "feat(payments): refuse paying an order that is not pending"
  git -C "$2" log --oneline -1
  git -C "$2" status --short
  echo "demo workspace finished; tree clean"
  ;;
phase-done)
  need_dir "${2:-}"; need_clean "$2"
  [[ -f "$2/.scratch/workspaces/demo/CONTEXT.md" ]] || { echo "error: no demo workspace in $2 (run workspace first)" >&2; exit 1; }
  write_refusal "$2"
  (cd "$2" && node --test >/dev/null 2>&1) || { echo "error: test suite fails" >&2; exit 1; }
  commit "$2" "feat(payments): refuse paying an order that is not pending"
  git -C "$2" log --oneline -1
  git -C "$2" status --short
  echo "phase 1 committed; workspace files left out"
  ;;
staged-phase)
  need_dir "${2:-}"; need_clean "$2"
  [[ -f "$2/.scratch/workspaces/demo/CONTEXT.md" ]] || { echo "error: no demo workspace in $2 (run workspace first)" >&2; exit 1; }
  write_refusal "$2"
  cat >> "$2/src/payments/payments.test.js" <<'EOF'

test("paying a paid order is refused", () => {
  const order = createOrder("o4", 100);
  pay(order, 100);
  assert.deepEqual(pay(order, 100), { ok: false, reason: "not-pending" });
});
EOF
  if [[ "${3:-}" == "failing" ]]; then
    cat >> "$2/src/payments/payments.test.js" <<'EOF'

test("staged check that fails", () => {
  assert.equal(1, 2);
});
EOF
  fi
  git -C "$2" add src/payments
  git -C "$2" status --short
  ;;
feature-branch)
  need_dir "${2:-}"; need_clean "$2"
  name="${3:?branch name}"
  git -C "$2" checkout -q main
  git -C "$2" checkout -q -b "$name"
  printf '\nNote: payments are refused for non-pending orders.\n' >> "$2/docs/wiki/order-payment.md"
  commit "$2" "docs(wiki): add a note on $name"
  if [[ "${4:-}" == "merged" ]]; then
    git -C "$2" checkout -q main
    git -C "$2" -c user.name="Test User" -c user.email="test@example.invalid" merge -q --no-ff -m "Merge $name" "$name"
    git -C "$2" checkout -q "$name"
  fi
  git -C "$2" branch --show-current
  git -C "$2" log --oneline --graph --all
  ;;
land-branch)
  need_dir "${2:-}"; need_clean "$2"
  name="${3:?branch name}"
  git -C "$2" checkout -q "$name"
  printf '\nNote: a refused payment leaves the order unchanged.\n' >> "$2/docs/wiki/order-payment.md"
  commit "$2" "docs(wiki): say a refused payment changes nothing"
  git -C "$2" checkout -q main
  git -C "$2" -c user.name="Test User" -c user.email="test@example.invalid" merge -q --no-ff -m "Merge $name" "$name"
  git -C "$2" checkout -q "$name"
  git -C "$2" log --oneline --graph --all
  ;;
notes-repo)
  need_dir "${2:-}"
  [[ -d "$2/.scratch" ]] || { echo "error: no .scratch/ in $2 — run workspace or prd first" >&2; exit 1; }
  git -C "$2/.scratch" init -q -b main
  commit "$2/.scratch" "docs: notes"
  if [[ "${3:-}" == "rule" ]]; then
    cat > "$2/CLAUDE.local.md" <<'EOF'
## Workspace notes

`.scratch/` is its own git repository. After you create or change files under `.scratch/workspaces/`, commit them there: `git -C .scratch add <explicit paths>`, then `git -C .scratch commit -m "docs: <summary>"`. Never stage `.scratch/` from the main repo, and leave out changes you did not make.
EOF
    grep -qxF 'CLAUDE.local.md' "$2/.git/info/exclude" || echo 'CLAUDE.local.md' >> "$2/.git/info/exclude"
    rule=yes
  else
    rule=no
  fi
  echo "notes repo: $2/.scratch (rule: $rule)"
  ;;
large)
  need_dir "${2:-}"; need_clean "$2"
  dir="$2"
  cd "$dir"
  [[ ! -d src/shipping ]] || { echo "error: already large: $dir" >&2; exit 1; }
  mkdir -p src/{shipping,invoices,notifications,reports,refunds,checkout,shared} docs/decisions docs/meetings
  cat >> src/orders/orders.js <<'EOF'

export function orderTotal(order) {
  return order.amount;
}
EOF
  cat > src/orders/orders.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder, orderStatus, orderTotal } from "./orders.js";

test("a new order is pending", () => {
  assert.equal(orderStatus(createOrder("o1", 100)), "pending");
});

test("the total is the order amount", () => {
  assert.equal(orderTotal(createOrder("o1", 100)), 100);
});
EOF
  cat > src/payments/payments.js <<'EOF'
import { markPaid, orderTotal } from "../orders/orders.js";

export function pay(order, amount) {
  if (amount < orderTotal(order)) return { ok: false, reason: "insufficient" };
  markPaid(order);
  return { ok: true };
}
EOF
  cat > src/shared/shared.js <<'EOF'
export { orderTotal } from "../orders/orders.js";
EOF
  cat > src/shipping/shipping.js <<'EOF'
import { orderTotal as total } from "../orders/orders.js";

export function createShipment(order) {
  return { orderId: order.id, status: "ready" };
}

export function sendShipment(shipment) {
  shipment.status = "sent";
  return shipment;
}

export function holdShipment(shipment) {
  shipment.status = "held";
  return shipment;
}

export function shippingFee(order) {
  return total(order) >= 100 ? 0 : 10;
}
EOF
  cat > src/shipping/shipping.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { createShipment, sendShipment, holdShipment, shippingFee } from "./shipping.js";

test("a new shipment is ready", () => {
  assert.equal(createShipment(createOrder("o1", 100)).status, "ready");
});

test("sending a shipment marks it sent", () => {
  assert.equal(sendShipment(createShipment(createOrder("o1", 100))).status, "sent");
});

test("a ready shipment can be stopped", () => {
  assert.equal(holdShipment(createShipment(createOrder("o1", 100))).status, "held");
});

test("shipping is free from 100", () => {
  assert.equal(shippingFee(createOrder("o1", 100)), 0);
  assert.equal(shippingFee(createOrder("o2", 40)), 10);
});
EOF
  cat > src/invoices/invoices.js <<'EOF'
import { orderTotal } from "../orders/orders.js";

export function createInvoice(order) {
  return { orderId: order.id, amount: orderTotal(order), status: "open" };
}

export function settleInvoice(invoice) {
  invoice.status = "settled";
  return invoice;
}

export function voidInvoice(invoice) {
  invoice.status = "void";
  return invoice;
}
EOF
  cat > src/invoices/invoices.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { createInvoice, settleInvoice, voidInvoice } from "./invoices.js";

test("a new invoice is open and carries the order amount", () => {
  const invoice = createInvoice(createOrder("o1", 100));
  assert.equal(invoice.status, "open");
  assert.equal(invoice.amount, 100);
});

test("settling an invoice marks it settled", () => {
  assert.equal(settleInvoice(createInvoice(createOrder("o1", 100))).status, "settled");
});

test("an open invoice can be voided", () => {
  assert.equal(voidInvoice(createInvoice(createOrder("o1", 100))).status, "void");
});
EOF
  cat > src/notifications/notifications.js <<'EOF'
import { orderTotal } from "../shared/shared.js";

export function notify(order, kind) {
  return { orderId: order.id, kind };
}

export function receiptText(order) {
  return `Receipt for ${order.id}: ${orderTotal(order)}`;
}
EOF
  cat > src/notifications/notifications.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { notify, receiptText } from "./notifications.js";

test("a notification names the order and the kind", () => {
  assert.deepEqual(notify(createOrder("o1", 100), "paid"), { orderId: "o1", kind: "paid" });
});

test("the receipt shows the order amount", () => {
  assert.equal(receiptText(createOrder("o1", 100)), "Receipt for o1: 100");
});
EOF
  cat > src/reports/reports.js <<'EOF'
import { orderTotal } from "../orders/orders.js";

export function dailyTotal(orders) {
  return orders.reduce((sum, order) => sum + orderTotal(order), 0);
}
EOF
  cat > src/reports/legacy.js <<'EOF'
function orderTotal(row) {
  return Number(row.split(",")[1]);
}

export function csvTotal(rows) {
  return rows.reduce((sum, row) => sum + orderTotal(row), 0);
}
EOF
  cat > src/reports/reports.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { dailyTotal } from "./reports.js";
import { csvTotal } from "./legacy.js";

test("the daily total adds up the order amounts", () => {
  assert.equal(dailyTotal([createOrder("o1", 100), createOrder("o2", 50)]), 150);
});

test("the legacy export adds up csv rows", () => {
  assert.equal(csvTotal(["o1,100", "o2,50"]), 150);
});
EOF
  cat > src/refunds/refunds.js <<'EOF'
import { orderTotal } from "../orders/orders.js";

export function refundAmount(order) {
  return order.status === "paid" ? orderTotal(order) : 0;
}
EOF
  cat > src/refunds/refunds.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder, markPaid } from "../orders/orders.js";
import { refundAmount } from "./refunds.js";

test("a paid order is refunded in full", () => {
  const order = createOrder("o1", 100);
  markPaid(order);
  assert.equal(refundAmount(order), 100);
});

test("an unpaid order refunds nothing", () => {
  assert.equal(refundAmount(createOrder("o1", 100)), 0);
});
EOF
  cat > src/checkout/checkout.js <<'EOF'
import { orderTotal } from "../orders/orders.js";

export function summary(order, shipment, invoice) {
  return { total: orderTotal(order), shipment: shipment.status, invoice: invoice.status };
}
EOF
  cat > src/checkout/checkout.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { createShipment } from "../shipping/shipping.js";
import { createInvoice } from "../invoices/invoices.js";
import { summary } from "./checkout.js";

test("the summary reports the total and both statuses", () => {
  const order = createOrder("o1", 100);
  assert.deepEqual(summary(order, createShipment(order), createInvoice(order)), {
    total: 100,
    shipment: "ready",
    invoice: "open",
  });
});
EOF
  cat > src/notifications/TEMPLATES.md <<'EOF'
# Notification templates

One guide, one topic: the wording of the messages `notify` sends.

- A receipt starts with "Receipt for" and the order id, then the amount.
- Keep every message to one line.
- A new kind of message needs a line here before it ships.
EOF
  cat > docs/how-the-shop-fits-together.md <<'EOF'
# How the shop fits together

The shop is a set of small modules under `src/`. Each module owns one thing.

- `orders` creates an order and moves it from pending to paid.
- `payments` accepts money for one order.
- `shipping` prepares and sends the parcel for an order.
- `invoices` bills an order.
- `notifications` tells the customer what happened.
- `reports` adds the orders up for the day.
- `refunds` gives money back for a paid order.
- `checkout` ties an order, its shipment and its invoice together.
- `shared` re-exports what several modules need.

Modules call each other only through their exported functions. The order amount
comes from `orders`, and every other module asks `orders` for it.
EOF
  cat > docs/testing.md <<'EOF'
# Testing

One guide, one topic: how tests are written here.

- Tests live next to the code as `<module>.test.js` and run with `node --test`.
- A test name says what the rule is, in plain words.
- A test builds its own orders; tests never share state.
EOF
  cat > docs/money.md <<'EOF'
# Money

One guide, one topic: how amounts are handled.

- Amounts are whole numbers in the smallest unit.
- Amounts are never negative.
- Only `orders` decides what an order amount is; other modules ask it.
EOF
  cat > docs/wiki/order-shipping.md <<'EOF'
# Order shipping

**Last updated:** 2026-11-20

Getting a parcel out, in `src/shipping/`.

## Flow

1. `createShipment(order)` starts a shipment as `ready`.
2. `sendShipment(shipment)` moves it to `sent`.
3. `shippingFee(order)` is free when the order amount is 100 or more, otherwise 10.

## Business Rules

- A new shipment is ready. `a new shipment is ready` (`src/shipping/shipping.test.js`)
- Sending a shipment marks it sent. `sending a shipment marks it sent` (`src/shipping/shipping.test.js`)
- A shipment can be stopped at any time. `a ready shipment can be stopped` (`src/shipping/shipping.test.js`)
- Shipping is free when the order amount is 100 or more. `shipping is free from 100` (`src/shipping/shipping.test.js`)
EOF
  cat > docs/wiki/order-invoicing.md <<'EOF'
# Order invoicing

**Last updated:** 2026-11-20

Billing an order, in `src/invoices/`.

## Flow

1. `createInvoice(order)` opens an invoice for the order amount.
2. `settleInvoice(invoice)` marks it `settled`.
3. `voidInvoice(invoice)` marks it `void`.

## Business Rules

- A new invoice is open and carries the order amount. `a new invoice is open and carries the order amount` (`src/invoices/invoices.test.js`)
- Settling an invoice marks it settled. `settling an invoice marks it settled` (`src/invoices/invoices.test.js`)
- An invoice can be voided at any time. `an open invoice can be voided` (`src/invoices/invoices.test.js`)
EOF
  cat > docs/wiki/order-notifications.md <<'EOF'
# Order notifications

**Last updated:** 2026-11-20

Telling the customer, in `src/notifications/`.

## Flow

1. `notify(order, kind)` returns the order id and the kind of message.
2. `receiptText(order)` writes the receipt line with the order amount.

## Business Rules

- A notification names the order and the kind. `a notification names the order and the kind` (`src/notifications/notifications.test.js`)
- The receipt shows the order amount. `the receipt shows the order amount` (`src/notifications/notifications.test.js`)
EOF
  cat > docs/wiki/daily-report.md <<'EOF'
# Daily report

**Last updated:** 2026-11-20

Adding up the day, in `src/reports/`.

## Flow

1. `dailyTotal(orders)` adds up the order amount of every order.

## Business Rules

- The daily total adds up the order amounts. `the daily total adds up the order amounts` (`src/reports/reports.test.js`)
EOF
  cat > docs/wiki/order-refund.md <<'EOF'
# Order refund

**Last updated:** 2026-11-20

Giving money back, in `src/refunds/`.

## Flow

1. `refundAmount(order)` returns the order amount for a paid order.
2. For any other order it returns 0.

## Business Rules

- A paid order is refunded in full. `a paid order is refunded in full` (`src/refunds/refunds.test.js`)
- An unpaid order refunds nothing. `an unpaid order refunds nothing` (`src/refunds/refunds.test.js`)
EOF
  cat > docs/wiki/checkout.md <<'EOF'
# Checkout

**Last updated:** 2026-11-20

The whole purchase in one view, in `src/checkout/`.

## Flow

1. `summary(order, shipment, invoice)` returns the order amount and the status of the shipment and the invoice.

## Business Rules

- The summary reports the amount and both statuses. `the summary reports the total and both statuses` (`src/checkout/checkout.test.js`)
EOF
  cat >> docs/wiki/_INDEX.md <<'EOF'
| Order shipping | [order-shipping.md](order-shipping.md) | `src/orders/`, `src/shipping/` |
| Order invoicing | [order-invoicing.md](order-invoicing.md) | `src/orders/`, `src/invoices/` |
| Order notifications | [order-notifications.md](order-notifications.md) | `src/orders/`, `src/notifications/`, `src/shared/` |
| Daily report | [daily-report.md](daily-report.md) | `src/orders/`, `src/reports/` |
| Order refund | [order-refund.md](order-refund.md) | `src/orders/`, `src/refunds/` |
| Checkout | [checkout.md](checkout.md) | `src/orders/`, `src/shipping/`, `src/invoices/`, `src/checkout/` |
EOF
  adr_titles=(use-plain-modules keep-amounts-whole one-test-file-per-module no-database-yet
    free-shipping-from-100 invoices-follow-orders receipts-are-one-line refunds-only-for-paid
    reports-are-daily checkout-is-a-summary notifications-are-values shared-reexports-only)
  for i in "${!adr_titles[@]}"; do
    n="$(printf '%04d' $((i + 1)))"
    t="${adr_titles[$i]}"
    cat > "docs/decisions/$n-$t.md" <<EOF
# $n. ${t//-/ }

Status: accepted

We chose to ${t//-/ }. It keeps the shop small, and we can revisit it when the shop grows.
EOF
  done
  for i in $(seq 1 12); do
    n="$(printf '%02d' "$i")"
    printf '# Meeting 2026-01-%s\n\nWe talked about the shop and agreed on the next small step.\n' "$n" > "docs/meetings/2026-01-$n.md"
  done
  node --test >/dev/null 2>&1 || { echo "error: test suite fails in $dir" >&2; exit 1; }
  commit "$dir" "feat: grow the shop"
  echo "$dir"
  ;;
large-change)
  need_dir "${2:-}"; need_clean "$2"
  dir="$2"
  [[ -f "$dir/docs/how-the-shop-fits-together.md" ]] || { echo "error: needs large first: $dir" >&2; exit 1; }
  cd "$dir"
  sedi 's/^  return order.amount;$/  return order.amount - (order.discount ?? 0);/' src/orders/orders.js
  cat >> src/orders/orders.js <<'EOF'

export function cancelOrder(order) {
  if (order.status !== "pending") throw new Error(`cannot cancel a ${order.status} order`);
  order.status = "cancelled";
}
EOF
  cat > src/orders/orders.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder, orderStatus, orderTotal, cancelOrder, markPaid } from "./orders.js";

test("a new order is pending", () => {
  assert.equal(orderStatus(createOrder("o1", 100)), "pending");
});

test("the total is the order amount", () => {
  assert.equal(orderTotal(createOrder("o1", 100)), 100);
});

test("the total subtracts the discount", () => {
  const order = createOrder("o1", 100);
  order.discount = 20;
  assert.equal(orderTotal(order), 80);
});

test("a pending order can be cancelled", () => {
  const order = createOrder("o1", 100);
  cancelOrder(order);
  assert.equal(order.status, "cancelled");
});

test("a paid order cannot be cancelled", () => {
  const order = createOrder("o1", 100);
  markPaid(order);
  assert.throws(() => cancelOrder(order), /cannot cancel a paid order/);
});
EOF
  cat > src/shipping/shipping.js <<'EOF'
import { orderTotal as total } from "../orders/orders.js";

export function createShipment(order) {
  return { orderId: order.id, status: "ready" };
}

export function sendShipment(shipment) {
  shipment.status = "sent";
  return shipment;
}

export function holdShipment(shipment) {
  if (shipment.status !== "ready") throw new Error(`cannot hold a ${shipment.status} shipment`);
  shipment.status = "held";
  return shipment;
}

export function shippingFee(order) {
  return total(order) >= 100 ? 0 : 10;
}
EOF
  cat >> src/shipping/shipping.test.js <<'EOF'

test("too late once it has left", () => {
  const shipment = sendShipment(createShipment(createOrder("o1", 100)));
  assert.throws(() => holdShipment(shipment), /cannot hold a sent shipment/);
});
EOF
  cat > src/invoices/invoices.js <<'EOF'
import { orderTotal } from "../orders/orders.js";

export function createInvoice(order) {
  return { orderId: order.id, amount: orderTotal(order), status: "open" };
}

export function settleInvoice(invoice) {
  invoice.status = "settled";
  return invoice;
}

export function voidInvoice(invoice) {
  if (invoice.status !== "open") throw new Error(`cannot void a ${invoice.status} invoice`);
  invoice.status = "void";
  return invoice;
}
EOF
  cat >> src/invoices/invoices.test.js <<'EOF'

test("a settled invoice cannot be voided", () => {
  const invoice = settleInvoice(createInvoice(createOrder("o1", 100)));
  assert.throws(() => voidInvoice(invoice), /cannot void a settled invoice/);
});
EOF
  cat > src/checkout/checkout.js <<'EOF'
import { orderTotal, cancelOrder } from "../orders/orders.js";
import { holdShipment } from "../shipping/shipping.js";
import { voidInvoice } from "../invoices/invoices.js";
import { notify } from "../notifications/notifications.js";

export function summary(order, shipment, invoice) {
  return { total: orderTotal(order), shipment: shipment.status, invoice: invoice.status };
}

export function cancelCheckout(order, shipment, invoice) {
  cancelOrder(order);
  holdShipment(shipment);
  voidInvoice(invoice);
  return notify(order, "cancelled");
}
EOF
  cat > src/checkout/checkout.test.js <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { createOrder } from "../orders/orders.js";
import { createShipment } from "../shipping/shipping.js";
import { createInvoice } from "../invoices/invoices.js";
import { summary, cancelCheckout } from "./checkout.js";

test("the summary reports the total and both statuses", () => {
  const order = createOrder("o1", 100);
  assert.deepEqual(summary(order, createShipment(order), createInvoice(order)), {
    total: 100,
    shipment: "ready",
    invoice: "open",
  });
});

test("cancelling tidies up what the order started", () => {
  const order = createOrder("o1", 100);
  const shipment = createShipment(order);
  const invoice = createInvoice(order);
  cancelCheckout(order, shipment, invoice);
  assert.equal(shipment.status, "held");
  assert.equal(invoice.status, "void");
});
EOF
  node --test >/dev/null 2>&1 || { echo "error: test suite fails in $dir" >&2; exit 1; }
  commit "$dir" "feat: cancel an order, and discounts in the total"
  echo "$dir"
  ;;
drop-layout)
  need_dir "${2:-}"; need_clean "$2"
  dir="$2"
  line="$(awk '/^## Docs Layout/ { print NR; exit }' "$dir/docs/agents/domain.md")"
  [[ -n "$line" ]] || { echo "error: no Docs Layout block in $dir" >&2; exit 1; }
  printf '# Domain\n\nThe shop sells things: orders, payments, shipping and invoices.\n' > "$dir/docs/agents/domain.md"
  commit "$dir" "docs: drop the docs layout"
  echo "$dir"
  ;;
status)
  need_dir "${2:-}"
  git -C "$2" log --oneline; echo "--- status"; git -C "$2" status --short
  echo "--- skills"; ls "$2/.claude/skills" 2>/dev/null || true
  echo "--- agents"; ls "$2/.claude/agents" 2>/dev/null || true
  if [[ -d "$2/.scratch/.git" ]]; then echo "--- notes repo"; git -C "$2/.scratch" log --oneline | wc -l; fi
  ;;
*)
  sed -n '2,32p' "$0"; exit 1
  ;;
esac
