# Task Plan: Link TASK entries to GitHub issues, as BUG and FEAT are

**Task:** TASK-005
**Status:** In Progress
**Created:** 2027-01-01

## Summary

Give `TASK` entries the GitHub linking that `BUG` and `FEAT` entries already have:
import from an issue, optional mirroring out, a `GitHub:` field, and the close offer
at a final status.

## Motivation

GitHub issue jhrg/swe-claude#14. TASK-003 left tasks out as internal engineering
work, but teams tracking work in GitHub Projects want maintenance work on the same
board, linked to the repo log.

## Related requirements / constraints

None. Reverses a scope decision in TASK-003 (`ai-plans/task-github-issues-plan.md`).

## Scope

**In scope:**
- `template/.claude/commands/plan-task.md`: issue import (`#N`, `owner/repo#N`,
  URL), mirroring when the mirror list includes `TASK`, the close offer on resuming a
  finished linked task, GitHub lines in the report. Wording follows `fix-bug.md`.
- `template/CLAUDE.md`: TASK in "Linking to GitHub issues" and the command table.
- `template/project.md`, `template/.claude/commands/init-planning.md`: mirror list
  can name `TASK`; default `BUG, FEAT, TASK`.
- `template/ai-docs/tasks/TASK-LOG.md`: `GitHub:` convention and example line.
- `README.md`, `docs/HOWTO.md`, `Claude-outputs/gh-project-readme.md`.

**Out of scope:** a `/tasks` board or status command; `settings.json` (GitHub
writes stay confirm-each-time); `examples/bes/project.md` (tracker still `TBD`);
`/trace`, `/audit-plan`, `/features`, `_template-task.md`; two-way sync.

## Approach

1. Edit `plan-task.md` using `fix-bug.md`'s step 1, step 4, "Importing an issue",
   and "Mirroring a new bug" as the model.
2. Update `template/CLAUDE.md`, `template/project.md`, `init-planning.md`, and the
   TASK-LOG blank.
3. Update `README.md`, `docs/HOWTO.md`, `Claude-outputs/gh-project-readme.md`.

Completeness check: `grep -rn "aren't linked\|BUG, FEAT\|BUG or FEAT\|BUG and FEAT"`
over `template/`, `docs/`, `README.md`, and the board README. Each hit must either
include TASK or be deliberately BUG/FEAT-only.

## Verification

- The grep above.
- Scratch repo `/tmp/swe-test` installed with `-p python`, and
  `Issue tracker: github jhrg/swe-claude, mirror: BUG, FEAT, TASK`:
  `/plan-task #14` imports (decline the comment offer); `/plan-task "bump pytest"`
  shows the mirror offer (decline); a `Done` linked task resumed with
  `/plan-task TASK-001` shows the close offer (decline). With `mirror: BUG, FEAT`:
  no mirror offer, and import still works.

## Risks

- Repos whose `project.md` says `mirror: BUG, FEAT` won't mirror tasks. That's
  intended: they opted into a list, and import and the close offer still work.
- The scratch test reads the real issue #14. Every write offer must be declined.

## Open questions

- None blocking.

## Work log

### 2027-01-01 18:50 MST — Plan created

**Prompt:**

> plane GH issue #14: Extend the process so that it can track tasks just as it now
> tracks features and bugs

Decided with the user: GitHub linking only (no `/tasks` board); default mirror list
`BUG, FEAT, TASK`. Branch `jhrg/task-github-linking`. Logged TASK-005 with
`GitHub: jhrg/swe-claude#14` by hand; drafted this plan.

### 2027-01-01 18:51 MST — Implemented; interactive test not yet run

Edited `plan-task.md` (import, mirror, close offer on resume, report), modeled on
`fix-bug.md`; `template/CLAUDE.md` (TASK linked, `/plan-task` close-offer
trigger, `Refs TASK-004`, command row); `template/project.md` and
`init-planning.md` (mirror list names TASK, default `BUG, FEAT, TASK`); the
TASK-LOG blank (`GitHub:` convention and example line); `README.md`,
`docs/HOWTO.md`, the board README. The completeness grep is clean: every
`BUG, FEAT` hit now includes TASK, and no "TASK entries aren't linked" remains.
Left: the scratch-repo test of `/plan-task #14`, mirroring, and the close offer
(needs an interactive `claude` session; decline every write); commit and PR.
