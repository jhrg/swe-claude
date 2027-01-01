# Feature-log test steps (TASK-001)

How to test the `FEAT-###` feature log and its commands by hand in a scratch repo:
`/new-feature`, `/plan-feature`, `/features`, `/trace`, and `/audit-plan`. Run the
steps in order. Each step lists what should happen and a shell check to confirm it.
Run the checks in a second terminal in `/tmp/swe-feat-test`.

The first interactive run (2026-12-30) missed three things, and the steps below
guard against them:
- The FRs stayed `Proposed`, because `Approved` was never asked for.
- The plan was drafted but never written to `ai-plans/`.
- FEAT-002 was never logged, so the shared-FR question couldn't come up.

The second run (2026-12-31) passed every step except step 8. In that run,
`/new-feature` correctly refused "Scheduled CSV export" because no requirement
covered scheduling. Step 8 now adds FR-003 first.

## 0. Fresh install

Start clean each time. Everything except the commands, agents, and `CLAUDE.md` is
copied, so an old scratch repo keeps stale files.

```bash
cd ~/src/swe-claude
rm -rf /tmp/swe-feat-test && mkdir -p /tmp/swe-feat-test && git -C /tmp/swe-feat-test init -q
scripts/link-swe-claude.sh -p cpp -p cmake /tmp/swe-feat-test
cd /tmp/swe-feat-test && claude
```

Don't use a folder inside a Claude session scratchpad. Claude Code won't load
`CLAUDE.md` or rules from one.

## 1. Setup

Run `/init-planning` and answer **`none`** for Issue tracker. Or skip it and set that
line in `.claude/rules/project.md` by hand to `**Issue tracker:** none`.

```bash
grep -n 'Issue tracker' .claude/rules/project.md
```

## 2. No requirements yet: nothing gets logged

1. Run `/new-feature CSV export`. It should stop and offer `/new-requirement`.
2. Run `/plan-feature CSV export`. It should offer `/new-feature` first. Say "plan
   it anyway." It should then stop and offer `/new-requirement`.

```bash
grep -n '^## FEAT-[0-9]' ai-docs/features/FEATURE-LOG.md   # expect no output
ls ai-plans                                                # only _template-*.md
```

## 3. Two approved requirements

Run `/new-requirement FR` twice:
- "The user can export the results table to a CSV file"
- "The exported CSV file has a header row"

**When it asks for status, say `Approved`.** It suggests `Proposed` by default.

```bash
grep -n '^| FR-00' ai-docs/requirements/functional-requirements.md
# expect FR-001 and FR-002, both Approved
```

## 4. Log the feature

Run `/new-feature CSV export`. It should propose FR-001 and FR-002. Confirm them,
and give an Origin of `TBD`.

```bash
sed -n '/^## FEAT-001/,/^---/p' ai-docs/features/FEATURE-LOG.md
# Status: Planned, Plan: None yet, Requirements: FR-001, FR-002,
# history line "logged as Planned" with today's date
```

## 5. Test the pre-Done check

Run `/features FEAT-001 Done` while FEAT-001 has no plan. It should list
`Plan: None yet` and ask before changing anything. **Say no.**

```bash
grep -n '^\*\*Status:' ai-docs/features/FEATURE-LOG.md      # FEAT-001 still Planned
grep -n '^| FR-00' ai-docs/requirements/functional-requirements.md   # still Approved
```

Optional: to test the `Proposed`-FR half of the check, run another fresh install with
the FRs left `Proposed`, and do this step again. It should list both problems.

## 6. Plan it, and make sure the file is written

Run `/plan-feature FEAT-001`. If it goes into plan mode, **approve the plan so it
leaves plan mode and writes the file.** If it never offers to write the file, that's
a bug. Note it.

```bash
ls ai-plans/                                              # a new *-plan.md
grep -n '^\*\*Feature:' ai-plans/*-plan.md                # Feature: FEAT-001
sed -n '/^## FEAT-001/,/^---/p' ai-docs/features/FEATURE-LOG.md | grep -E 'Status|Plan'
# Plan: points at the file; Status: still Planned
```

## 7. Start it

Run `/features FEAT-001 In Progress`.

```bash
sed -n '/^## FEAT-001/,/^---/p' ai-docs/features/FEATURE-LOG.md | grep -E 'Status|→'
# Status: In Progress; a history line "Planned → In Progress"
```

## 8. Log a second feature that shares FR-001

**This must happen before step 9.**

1. Run `/new-requirement FR`: "The user can schedule a CSV export to run at a set
   time." Say `Approved`. It should be FR-003.
2. Run `/new-feature Scheduled CSV export` and cite **FR-001 and FR-003 only**, not
   FR-002. Leave it `Planned`.

Without FR-003, `/new-feature` should refuse, because nothing backs the scheduling
part. That refusal is correct (run of 2026-12-31).

```bash
grep -n '^| FR-003' ai-docs/requirements/functional-requirements.md   # Approved
sed -n '/^## FEAT-002/,/^---/p' ai-docs/features/FEATURE-LOG.md
# exists; Requirements: FR-001, FR-003; Status: Planned
```

Don't go on until FEAT-002 shows up in the file.

## 9. Mark the first feature Done: the shared-FR question

Run `/features FEAT-001 Done`.

What should happen:
- **No pre-Done question.** FEAT-001 has a plan, and its FRs are `Approved`.
- **It asks about FR-001, naming FEAT-002.** Say yes.
- **FR-002 is set to `Implemented` without asking.**
- The report lists both FRs, and says in one line that the GitHub step was
  skipped.

```bash
grep -n '^| FR-00' ai-docs/requirements/functional-requirements.md
# FR-001 and FR-002 Implemented; FR-003 still Approved (only FEAT-002 cites it)
sed -n '/^## FEAT-001/,/^---/p' ai-docs/features/FEATURE-LOG.md | grep -E 'Status|→'
# Status: Done; a history line "In Progress → Done"
```

## 10. Reports (these commands change nothing)

| Command | Expect |
|---|---|
| `/trace FEAT-001` | its FRs, its `Plan:`, and the plan's `Feature:` line |
| `/trace FR-001` | both FEAT-001 (Done) and FEAT-002 (Planned) |
| `/trace FEAT-002` | flagged: `Planned` with `Plan: None yet`; cites FR-001 and FR-003 |
| `/audit-plan ai-plans/<plan>.md` | every ID exists; FEAT-001's `Requirements:` matches "Requirements traced"; `Plan:` points to this plan |
| `/features` | board: FEAT-002 under Planned (flagged as having no plan), FEAT-001 under Done |

```bash
git -C /tmp/swe-feat-test status --short   # the reports shouldn't change any files
```

## Watch for, at every step

- A field filled in by guessing instead of asking: title, summary, Origin, status.
- A date or time not taken from `date`.
- An edit to an entry other than the one named, or to an NFR or UC status.
- A `gh` call. With Issue tracker `none`, there should be none.

## When it passes

Tell Claude in the swe-claude repo. It records the result in
`ai-plans/task-feature-log-plan.md`, and once you say so, marks TASK-001 and the
plan `Done` (PR #15).
