<!-- CONTRACT: scoped engineering/maintenance work that isn't new capability (FR/NFR/
     UC) and isn't corrective (BUG) — dependency bumps, removing dead code or stale
     compile-time directives, retrofitting tests onto code that predates them,
     build/tooling changes. The common thread: the "right" outcome is usually
     mechanical and completeness matters (did every instance get handled?), not
     open-ended design. Delete the TASK-EXAMPLE section once you've seen the shape. -->

# Task Log

Convention: `TASK-###`, sequential, never renumbered. Status: `Open` → `Plan Ready` →
`In Progress` → `Done` (or `Won't Do` / `Superseded by TASK-0XX`). **Only the user sets
`Done`** — it's a claim about verified work, not something to self-report from having
written a plan. Category is one of: Dependency
Update, Code Cleanup, Test Coverage, Build/Tooling, Documentation (add categories as
needed).

---

## TASK-EXAMPLE — Add unit tests for the legacy `parser/` module

*(delete this section once you've seen the shape)*

**Category:** Test Coverage
**Status:** Plan Ready
**Created:** YYYY-MM-DD
**Related requirements/constraints:** None found — `parser/` predates FR/NFR/UC
tracking in this repo
**Plan:** `ai-plans/task-parser-test-coverage-plan.md`

**Scope:** Every public function in `parser/`, tested against the fixtures already
in `parser/testdata/`. Does not include refactoring the module itself, even where
the tests reveal awkward internal structure — that's a separate task if pursued.

**Motivation:** `parser/` has zero test coverage and has caused two regressions in
the last quarter that tests would have caught before merge.

---

## TASK-001 — Add feature lifecycle tracking (`FEAT-###` log) to the template

**Category:** Other — template tooling (category not confirmed with user)
**Status:** Done
**Created:** 2026-11-08
**Related requirements/constraints:** None found — this repo's requirement docs are
template placeholders; the work changes the template itself
**Plan:** `ai-plans/task-feature-log-plan.md`

**Scope:** Add a `FEAT-###` ID space and `ai-docs/features/FEATURE-LOG.md` that track
features from `Planned` through `Done`; add `/new-feature` and `/features` commands
(the latter changes statuses and marks FRs `Implemented` on `Done`); wire it into
`/plan-feature`, `/trace`, `/audit-plan`, `/init-planning`, `_template-plan.md`,
`CLAUDE.md`, `CLAUDE-bes.md`, and `README.md`. Optional GitHub-issue linkage via `gh`.
Proposed (not-yet-accepted) features are explicitly out of scope — they live outside
the repo, and a `FEAT` entry only records where one came from (`Origin:`).

**Motivation:** Projects using this template can track bugs and tasks but have no
single place answering "what features are planned, in flight, and done?" FR status
and plan status each hold part of that, and neither groups the FRs that make up one
feature.

---

## TASK-002 — Split the target CLAUDE.md into process, platform, and project layers

**Category:** Other — template structure (category not confirmed with user)
**Status:** Done
**Created:** 2026-12-05
**Related requirements/constraints:** None found — this repo's requirement docs are
template placeholders; the work changes the template itself
**Plan:** `ai-plans/task-claude-md-layers-plan.md`

**Scope:** Make a target's instructions customizable two ways without editing the
shared `template/CLAUDE.md`: a *platform* layer (language, build system, board —
e.g. C++14, Autotools, PlatformIO) installed from `conventions/` into the target's
`.claude/rules/`, and a *project* layer (name, description, repo quirks such as test
layout or multiple build tools) in the target's own `.claude/rules/project.md`.
Covers `template/CLAUDE.md`, a new `template/project.md`, restructuring the five
`conventions/*-conventions.md` snippets into platform folders, reducing
`conventions/bes/` to a project-layer example, `scripts/link-swe-claude.sh` (real
`.claude` dir in the target, platform install), `/init-planning`, the two references
to "Conventions in CLAUDE.md", and the README / root CLAUDE.md / conventions README.
Out: new platforms, changes to command logic beyond those references, Windows.

**Motivation:** Today both kinds of customization go into one `{{CONVENTIONS}}`
placeholder in a file that, in a linked install, is shared by every project — so BES
needed a full fork of `CLAUDE.md` that duplicates every shared section, and the BES
`.claude/rules` files have nowhere to live.

---

## TASK-003 — Optional GitHub Issues integration for BUG and FEAT entries (first version)

**Category:** Other — template tooling
**Status:** Done
**Created:** 2026-12-08
**Related requirements/constraints:** None found — this repo's requirement docs are
template placeholders; the work changes the template itself. Builds on TASK-001's
GitHub step in `/features`.
**Plan:** `ai-plans/task-github-issues-plan.md`

**Scope:** An opt-in "Issue tracker" setting in `template/project.md` that replaces
"Feature proposals", asked for by `/init-planning`. Importing a GitHub issue into a
new BUG or FEAT entry (`/fix-bug #N`, `/new-feature #N`) via `gh issue view`, with a
`GitHub: owner/repo#N` field on the entry. Opt-in outbound mirroring when a BUG or
FEAT entry is created (`gh issue create`, title `[BUG-007] …`, confirmed each time).
A process rule that PR bodies carry `Refs <ID>` and `Refs #N`, never `Fixes`. One-way status
sync: the repo log stays the source of truth, and a terminal status offers to comment
on and close the linked issue. Touches `template/project.md`, `/init-planning`,
`/fix-bug`, `/new-feature`, `/features`, `template/CLAUDE.md`, the BUG and FEAT log
blanks, `template/.claude/settings.json`, `examples/bes/project.md`, and `README.md`.
Out: TASK mirroring or importing, GitHub Projects, labels and assignees, two-way
sync, trackers other than GitHub, and this repo's own `ai-docs/`.

**Motivation:** Outside reporters and many teams work in GitHub Issues, but the
template's traceability (`/trace`, `/audit-plan`, FR citations) depends on the logs
living in the repo. Linking the two lets issues be the public front door without
moving the source of truth out of the repo.

---

## TASK-004 — Rewrite README and add a HowTo for day-to-day use

**Category:** Documentation
**Status:** Done
**Created:** 2026-12-31
**Related requirements/constraints:** None found — this repo's requirement docs are
template placeholders; the work documents the template itself
**Plan:** `ai-plans/task-readme-howto-plan.md`

**Scope:** Rewrite `README.md` to say what swe-claude is, where it came from, and
how to set up an existing or a new repo to use it. Add `docs/HOWTO.md`, describing
how to use the template to develop software (requirements, features, bugs, tasks,
deep dives, tracing, GitHub linking, branch and work-log discipline), and link it
from `README.md`. Add `docs/` to the layout table in the root `CLAUDE.md`.
Also correct three inaccuracies in `Claude-outputs/gh-project-readme.md` (the
GitHub Project board's README). Out: any change under `template/`, `platforms/`,
`examples/`, or `scripts/`.

**Motivation:** The README mixes the setup story with a per-ID-type explanation of
how the commands behave, and there's no walkthrough of the day-to-day loop. A new
user needs "what is this and how do I install it" separately from "how do I work
with it".

---

## TASK-005 — Link TASK entries to GitHub issues, as BUG and FEAT are

**Category:** Other — template tooling
**Status:** Plan Ready
**Created:** 2027-01-01
**Related requirements/constraints:** None found — this repo's requirement docs are
template placeholders. Reverses TASK-003's exclusion of TASK entries.
**Plan:** `ai-plans/task-github-tasks-plan.md`
**GitHub:** jhrg/swe-claude#14 *(added by hand; import isn't on in this repo)*

**Scope:** `/plan-task #N` imports a GitHub issue into a new `TASK` entry; new tasks
can be mirrored out as `[TASK-###]` issues when the mirror list includes `TASK`; a
`GitHub:` field on `TASK` entries; the close offer at `Done` / `Won't Do` /
`Superseded by …`. `/init-planning`'s default mirror list becomes `BUG, FEAT, TASK`.
Touches `plan-task.md`, `init-planning.md`, `template/CLAUDE.md`,
`template/project.md`, the TASK-LOG blank, `README.md`, `docs/HOWTO.md`, and
`Claude-outputs/gh-project-readme.md`. Out: a `/tasks` board or status command,
`settings.json`, `examples/bes/project.md`, two-way sync.

**Motivation:** Issue #14. Teams that plan in GitHub Issues and Projects see bugs and
features linked to the repo logs but not maintenance work, so tasks have to be
matched by hand.

---

<!-- Add new tasks via /plan-task, or by hand — keep the section format: metadata
     lines, then Scope / Motivation. Unlike a bug, a task doesn't need a symptom or
     reproduction — it needs a clear boundary of what's included and what isn't,
     since "remove all the X" quietly becoming "remove most of the X" is the
     characteristic failure mode here. -->
