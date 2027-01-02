# Developing software with swe-claude

This guide covers day-to-day work in a repo that already has swe-claude installed:
writing requirements, then taking features, bugs, and maintenance tasks from idea to
done. To install it, see the [README](../README.md).

## The idea

You write down what the system must do, as numbered entries in `ai-docs/`.
Claude reads those entries before it plans anything, and every plan it writes
says which entry each step is for. When something is asked for that no entry
(requirement, etc.) covers, Claude says so and offers to add one. It doesn't make
one up and plan against it.

Each piece of work is a log entry (`FEAT-###`, `BUG-###`, or `TASK-###`) with a plan
file in `ai-plans/`. Claude drafts the entry and the plan. You decide when the work
is done.

## Set up once per repo

1. **Install.** `scripts/link-swe-claude.sh -p <platform> … /path/to/repo`. See the
   [README](../README.md#set-up-an-existing-repo).
2. **Run `/init-planning`** in the repo. It reads the code for context, then asks
   you:
   - what the project is, and its 3–8 most important capabilities (these become the
     first `FR` entries)
   - any known performance, security, or compliance targets (`NFR`) and hard
     constraints (`IC`)
   - the answers to each installed platform's "Choices this platform needs"
     (compilers, test framework, …)
   - build and test commands, and other quirks a fresh session would get wrong
   - how work branches are named, e.g. `ab/<slug>`
   - where bug reports and feature ideas are collected (GitHub Issues, another
     tracker, or nowhere)

   It writes the answers to `.claude/rules/project.md` and the requirement files.
   Anything you don't know yet is written as `TBD`. Don't edit `CLAUDE.md`; it is
   shared by every repo that uses swe-claude.
3. **Decide whether to commit `ai-docs/` and `ai-plans/`.** The installer lists them
   in `.git/info/exclude`, so by default they stay private to your checkout. If your
   team should share the requirements and plans, remove the `/ai-docs` and
   `/ai-plans` lines from `.git/info/exclude` and commit them.

## What gets recorded

Every entry has an ID: a prefix and a three-digit number (`FR-012`). Numbers are
assigned in order and never reused. An entry that's dropped is marked `Deprecated`
or `Superseded by …`, not deleted, so old plans that cite it still make sense.

| ID | What it is | File |
|---|---|---|
| `FR` | Functional requirement: one testable thing the system must do | `ai-docs/requirements/functional-requirements.md` |
| `NFR` | Non-functional requirement: a quality target with a measure | `ai-docs/requirements/non-functional-requirements.md` |
| `UC` | Use case: an actor, a trigger, and a flow | `ai-docs/requirements/use-cases.md` |
| `IC` | Implementation constraint: a hard limit on *how* it's built | `ai-docs/constraints/implementation-constraints.md` |
| `ADR` | Decision record: why a choice was made | `ai-docs/decisions/DECISIONS.md` |
| `FEAT` | An accepted feature: groups the FR/NFR/UC IDs it delivers and links its plan | `ai-docs/features/FEATURE-LOG.md` |
| `BUG` | Behavior that deviates from a requirement or a reasonable expectation | `ai-docs/bugs/BUG-LOG.md` |
| `TASK` | Maintenance or engineering work: a dependency bump, dead-code removal, adding tests | `ai-docs/tasks/TASK-LOG.md` |

Statuses, and who changes them:

| Type | Status flow | Set by you only |
|---|---|---|
| `FR` / `NFR` | `Proposed` → `Approved` → `Implemented`, or `Deprecated` / `Superseded by …` | `Approved` |
| `FEAT` | `Planned` → `In Progress` → `Done`, or `Won't Do` / `Superseded by FEAT-…` | every change, using the `/features` command |
| `BUG` | `Open` → `Investigating` → `Fix Planned` → `Fixed`, or `Won't Fix` / `Duplicate of BUG-…` | `Fixed` |
| `TASK` | `Open` → `Plan Ready` → `In Progress` → `Done`, or `Won't Do` / `Superseded by TASK-…` | `Done` |

`Done` and `Fixed` mean the work was verified. Claude won't set either just because
a plan's steps are finished.

## Rules every workflow follows

These come from `CLAUDE.md`, so Claude follows them without being asked.

- **Clean tree, own branch.** Before it writes a log entry, a plan, or code, Claude
  runs `git status`. If there are uncommitted changes, it asks what to do with them.
  Each item gets its own branch, named as `project.md` says. Claude asks before it
  creates or switches a branch.
- **Work logs.** Every plan ends with a `## Work log`. The first entry quotes the
  prompt that started the plan. Each later session that works on the plan adds a
  timestamped entry saying what was done and what's left. This is how you, or a new
  session, pick up where the last one stopped.
- **No invented requirements.** If a feature has no FR, NFR, or UC behind it, Claude
  stops and offers `/new-requirement`. Unknown fields are written as `TBD`.
- **Constraints are flagged, not worked around.** If a plan would break an `IC`,
  Claude says so and asks. It doesn't quietly redesign around it.
- **Plans don't write code.** `/plan-feature`, `/fix-bug`, and `/plan-task` end with
  a plan for you to review. Implementing it is a separate request.

## Add or change requirements

Run `/new-requirement`, optionally with the type: `/new-requirement FR`. Claude finds
the next number, checks that no existing entry already covers it, asks for each
field, and shows you the entry before it adds it. A new FR or NFR starts as
`Proposed`; change it to `Approved` when it's agreed. To retire one, change its
status to `Deprecated` or `Superseded by FR-0XX`; don't delete the row.

Decisions (`ADR`) have no command. Add them to `ai-docs/decisions/DECISIONS.md` by
hand, or ask Claude to, following the shape of the example entry. Plans are checked
against accepted ADRs.

To check the requirement docs for vague, untestable, duplicate, or conflicting
entries, ask Claude to review them. It uses the `requirements-reviewer` subagent,
which reports and doesn't edit.

## Build a feature

A feature idea stays in your issue tracker until the project accepts it. Once
accepted:

1. **Make sure requirements back it.** Add any missing FR/NFR/UC with
   `/new-requirement`.
2. **Log it.** `/new-feature "export results as CSV"` (or `/new-feature #42` to
   import a GitHub issue). Claude proposes the FR/NFR/UC IDs that back it and
   confirms them with you. If none do, it stops and logs nothing. The entry is
   added as `FEAT-###`, status `Planned`.
3. **Plan it.** `/plan-feature FEAT-007`. Claude re-reads the requirement,
   constraint, and decision docs, looks at the relevant code, and writes
   `ai-plans/<slug>-plan.md`. Every phase cites the IDs it satisfies, and the plan
   lists each `IC` that applies and how the plan respects it. The `FEAT` entry's
   `Plan:` field is set to the file. For anything nontrivial, do this in plan mode
   (`Shift+Tab` twice).
4. **Check the plan.** `/audit-plan ai-plans/<slug>-plan.md` reports IDs that don't
   exist or are deprecated, steps with no citation, and related requirements the
   plan doesn't mention. It changes nothing.
5. **Start work.** `/features FEAT-007 In Progress`. Then ask Claude to implement
   the plan, one phase at a time if it's large. Each session adds a work-log entry.
6. **Open a PR.** The PR says `Refs FEAT-007`, and `Refs #42` if there's a linked
   issue. Never `Fixes` or `Closes`.
7. **Finish.** When the work is merged and verified, run `/features FEAT-007 Done`.
   If the feature has no plan, or cites an FR still `Proposed`, Claude lists that
   and asks whether to go ahead. On `Done`, each FR the feature cites is set to
   `Implemented`. If another open feature also cites that FR, Claude asks first.

`/features` with no arguments shows the board grouped by status, and lists stale
items: a `Planned` feature with no plan, a cited requirement that's been
deprecated, a plan path that no longer exists.

## Fix a bug

1. **Log it.** `/fix-bug "crash when the config file is empty"`, or `/fix-bug #57`
   to import a GitHub issue. Claude asks for a title, a severity, numbered steps to
   reproduce, and the expected and actual behavior. It won't assign a `BUG-###`
   until the steps are concrete. It also looks for a requirement the bug violates
   and asks you to confirm the match. Finding none is worth knowing: the correct
   behavior was never written down. You can use `/new-requirement` to add one.
2. **Root cause.** Claude sets the entry to `Investigating` and traces the code
   path without editing anything. If the area is large, it runs `/deep-dive` first.
   It records what it found, or what it has ruled out if the cause isn't certain.
3. **Plan.** Claude writes `ai-plans/bugfix-<slug>-plan.md`: root cause, fix
   approach and why that scope, regression risk, and verification steps built from
   the reproduction steps. The entry moves to `Fix Planned`.
4. **Fix and verify.** Ask Claude to implement the plan. The PR says `Refs BUG-012`.
   When the fix is merged and you've verified it, tell Claude to mark `BUG-012`
   `Fixed`, or edit the log yourself.

If a session ends partway through, `/fix-bug BUG-012` resumes from where the entry
left off.

## Do a maintenance task

Use a task for work that isn't new capability and isn't fixing a bug: upgrading
dependencies, removing stale `#ifdef`s, adding tests to old code, build changes,
docs, et cetera.

1. **Log and plan it.** `/plan-task "remove the HAVE_OLD_LIBXML2 branches"` (or
   `/plan-task #63` to import a GitHub issue). Claude
   asks for a title, a category, what's in scope, what's explicitly out, and why now.
   It pins the scope down before assigning a `TASK-###`, because tasks usually fail by
   missing a few instances, not by breaking the build. It looks for related
   requirements, but a task doesn't need any.
2. **Review the plan** in `ai-plans/task-<slug>-plan.md`. For mechanical work, the
   plan says how completeness is checked, such as a `grep` count before and after.
   The entry is now `Plan Ready`.
3. **Do it.** Set the entry to `In Progress` (edit the log, or ask Claude to),
   then ask Claude to carry out the plan. The PR says `Refs TASK-004`, and
   `Refs #63` if there's a linked issue.
4. **Finish.** Once it's merged and checked, set the entry to `Done`. If the task is
   linked to an issue, ask Claude to set it, or run `/plan-task TASK-004` after
   editing the log yourself, and Claude offers to close the issue.

`/plan-task TASK-004` resumes an existing task.

## Investigate code

`/deep-dive "how does request routing work"` (or a path, `/deep-dive src/billing`)
reads the code without changing it, compares what it finds with the requirement
docs, and answers you. It saves the findings to `ai-docs/deep-dives/<slug>.md`,
with the date and commit, so the next person doesn't repeat the investigation.
Before starting, it checks for an earlier note on the same area.

If it finds a bug, missing requirement, cleanup work, or something to build, it
points you to `/fix-bug`, `/new-requirement`, `/plan-task`, or `/plan-feature`.

## Trace an ID

`/trace FR-012` lists everywhere an ID is used: use cases, plans, bugs, tasks,
features, and code comments. It flags orphans: a requirement nothing implements, a
bug or task with no plan, a `Planned` feature with no plan. Like `/audit-plan`, it
only reports.

## GitHub issues (optional)

If `project.md` has `Issue tracker: github OWNER/REPO, mirror: BUG, FEAT, TASK`:

- `/fix-bug #N`, `/new-feature #N`, and `/plan-task #N` import an issue into a new
  entry, which records `GitHub: OWNER/REPO#N`.
- When you log a bug, feature, or task that didn't come from an issue, Claude offers
  to create one titled `[BUG-012] …`, `[FEAT-007] …`, or `[TASK-004] …`. The mirror
  list controls which types it offers for.
- When a linked entry reaches a final status (`Fixed`, `Done`, `Won't Do`, …),
  Claude offers to close the issue with a comment.

The log in the repo is the source of truth. Status goes from the log to the issue,
never back; closing an issue doesn't change the log. Claude shows every comment,
issue, or close before it runs it, and asks each time.

This optional feature needs the `gh` CLI, logged in; without it, Claude skips
the GitHub step and says so.

## Command reference

| Command | Use it to |
|---|---|
| `/init-planning` | Set up `project.md` and the first requirements |
| `/new-requirement [FR\|NFR\|UC\|IC]` | Add a requirement or constraint |
| `/new-feature <description or #N>` | Log an accepted feature as `FEAT-###` |
| `/plan-feature <FEAT-###>` | Write a feature plan that cites requirement IDs |
| `/features [FEAT-### <status>]` | Show the feature board, or change a feature's status |
| `/fix-bug <description, BUG-###, or #N>` | Log a bug, find the root cause, plan the fix |
| `/plan-task <description, TASK-###, or #N>` | Log a maintenance task and plan it |
| `/deep-dive <area or question>` | Investigate code read-only and save the findings |
| `/trace <ID>` | Find every reference to an ID |
| `/audit-plan <plan file>` | Check a plan's citations |
