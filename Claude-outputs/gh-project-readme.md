# Short description

Features, bugs, and tasks for swe-claude, a requirements-driven planning template for Claude Code.

---

# README

## swe-claude

[swe-claude](https://github.com/jhrg/swe-claude) is a Claude Code template for
**requirements-driven planning**. Requirements, use cases, and constraints are kept as
markdown with stable IDs (`FR-001`, `NFR-002`, `UC-003`, `IC-004`). Claude writes
implementation plans that cite those IDs, so each step can be traced back to what was
agreed. The template ships slash commands (`/plan-feature`, `/fix-bug`, `/plan-task`,
`/trace`, `/audit-plan`, …), plan templates, and per-platform rules (C++, CMake,
Autotools, Python, Java, PlatformIO). An install script adds it to other repos.

## What this board is for

This board shows the work on the template itself, so that more than one person can
see what's proposed, planned, in progress, and done:

- **Proposed features**: ideas that haven't been accepted yet. These live only here.
  The repo doesn't track them.
- **Bugs** in the commands, rules, templates, or install script.
- **Tasks**: maintenance and engineering work, such as testing a change on a
  throwaway repo.

## How it relates to the repo

The logs in the repo are the source of truth. This board is a view of them.

| Issue here | Log entry in the repo |
|---|---|
| An accepted feature | `FEAT-###` in `ai-docs/features/FEATURE-LOG.md`, planned with `/plan-feature` |
| A bug | `BUG-###` in `ai-docs/bugs/BUG-LOG.md`, with root cause and a plan from `/fix-bug` |
| A task | `TASK-###` in `ai-docs/tasks/TASK-LOG.md`, planned with `/plan-task` |

- A `BUG` or `FEAT` entry records its issue as `GitHub: jhrg/swe-claude#N`. This
  repo doesn't have issue import turned on yet, so for now that line is added by
  hand when the entry is logged.
- `TASK` entries aren't linked to issues. Put the `TASK-###` ID in the issue title
  so the two can be matched.
- Status flows **one way, from the log to the issue**. When a linked `BUG` or `FEAT`
  entry reaches a final status (`Fixed`, `Done`, `Won't Do`, …), Claude offers to
  close its issue. A task's issue is closed by hand when its entry is `Done`. Moving
  a card on this board doesn't change the log.
- PRs reference issues with `Refs #N`, never `Fixes #N`, so merging a PR doesn't
  close an issue before its log entry says the work is done.

## Status columns

| Status | Means |
|---|---|
| Backlog | Proposed, not yet accepted or investigated |
| Ready | Logged in the repo with a plan, not started |
| In progress | Being worked on, on its own `jhrg/<slug>` branch |
| In review | PR open |
| Done | Log entry at a final status and issue closed |

Milestones group issues toward a goal. Priority (P0–P2) and Size (XS–XL) are set by
hand.

## Opening an issue

Open an issue in [jhrg/swe-claude](https://github.com/jhrg/swe-claude/issues) and
add it to this board. For a bug, include the command you ran, the platform layers
installed (`-p …`), and what you expected to happen. For a feature, describe the
problem you're trying to solve, not only the solution you have in mind.
