# Task Plan: Rewrite README and add a HowTo for day-to-day use

**Task:** TASK-004
**Status:** Done
**Created:** 2026-12-31

## Summary

Split the user-facing docs in two: `README.md` covers what swe-claude is, where it
came from, and how to install it into an existing or new repo; `docs/HOWTO.md`
covers how to use it to develop software. The README links to the HowTo.

## Motivation

The README explains each ID type's behavior inline, next to the install steps, and
nothing walks through the actual loop (requirement → feature → plan → implement →
done; bug; task). Someone evaluating the template and someone using it daily need
different documents.

## Related requirements / constraints

None.

## Scope

**In scope:**
- `README.md`: rewrite. What it is, origin, what gets installed (layers), setup for
  an existing repo and for a new repo, design choices, link to the HowTo.
- `docs/HOWTO.md`: new. Setup-once steps, the ID types and their statuses, and one
  workflow each for requirements, features, bugs, tasks, deep dives, trace/audit,
  GitHub issues, and branch/work-log rules.
- Root `CLAUDE.md`: add a `docs/` row to the Layout table.
- `Claude-outputs/gh-project-readme.md`: fix the three inaccuracies found in review
  (issue import isn't on in this repo; the close offer covers only BUG and FEAT;
  the install script links and copies, not only links).

**Out of scope:** anything under `template/`, `platforms/`, `examples/`, `scripts/`.

## Approach

1. Re-read every command in `template/.claude/commands/`, `template/CLAUDE.md`,
   `template/project.md`, and `scripts/link-swe-claude.sh`, so each claim in the
   docs matches what the commands actually do (statuses, who sets what, file names).
2. Write `docs/HOWTO.md`.
3. Rewrite `README.md`, moving the per-ID-type behavior into the HowTo.
4. Add `docs/` to the root `CLAUDE.md` Layout table.

Completeness check: every command in `template/.claude/commands/` (10 files) is
named in the HowTo; every status value in the BUG, TASK, and FEAT logs appears in
the HowTo's status table.

## Verification

- `grep` each command name and each status value in `docs/HOWTO.md`.
- Check every relative link in both files resolves.
- Read the diff of `README.md` against the old version for dropped facts.

## Risks

- Dropping a fact the old README stated (the `paths:`-on-symlinks reason for
  copying rules, `.git/info/exclude`). Mitigated by the diff review.
- The origin paragraph: only what the repo shows is stated; the user should
  expand it.

## Open questions

- None blocking.

## Work log

### 2026-12-31 19:35 MST — Plan created

**Prompt:**

> is @Claude-outputs/gh-project-readme.md An accurate description of this repo? I
> want to update the @README.md to describe what the repo is, where it came from and
> how to configure an existing or new repo to use it. I want a separate HowTo
> document to desdcribe how to use the features to develop software (making
> features, tasks, bugs, ...). That HowTo should be linked from the @README.md

Branch `jhrg/readme-howto` created. Logged TASK-004, read the commands, process
file, project blank, and install script; drafted this plan.

### 2026-12-31 19:37 MST — Docs written and checked

Wrote `docs/HOWTO.md`, rewrote `README.md` (links to the HowTo), added `docs/`
to the root `CLAUDE.md` Layout table. Checks pass: all 10 commands and every BUG,
TASK, FEAT, and FR status appear in the HowTo; every relative link resolves. The
origin paragraph states only what the repo shows and needs the user's additions.
Left: user review, commit, PR; user sets `Done`.

### 2027-01-01 10:09 MST — Board README corrected

**Prompt:**

> fix the gh-project-readme issues too

Scope widened to include `Claude-outputs/gh-project-readme.md`. Fixed its three
inaccuracies: import is described as not yet on in this repo (link added by hand),
the close offer is limited to linked BUG/FEAT entries with task issues closed by
hand, and "links it into" became "adds it to". Left: user review, commit, PR.

### 2027-01-01 18:41 MST — Marked Done

**Prompt:**

> mark TASK-004 Done

PR #16 merged. Typo fix in the origin paragraph committed as `0b3034d`. At the
user's word, TASK-004 and this plan are set to `Done`.
