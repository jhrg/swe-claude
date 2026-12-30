# swe-claude

A Claude Code project template for **requirements-driven planning**: write your
functional requirements, non-functional requirements, use cases, and implementation
constraints as plain markdown with stable IDs, and have Claude produce implementation
plans that cite those IDs — instead of planning from a conversation's worth of
half-remembered context.

This is a sibling idea to session-continuity templates like
[claude-config-public](https://github.com/OPENDAP/claude-config-public), which solves
a different problem (picking a research project back up after a month away). This
template solves: *"before Claude plans a feature, has it actually read what we agreed
the system should do, and will the plan say which requirement each step satisfies?"*

## What you get

Everything a project receives lives in `template/`:

```
template/
  CLAUDE.md                                   # shared process rules, same in every repo
  project.md                                  # → .claude/rules/project.md: this repo's facts
  ai-docs/
    requirements/
      functional-requirements.md              # FR-001, FR-002, ...
      non-functional-requirements.md          # NFR-001, ...
      use-cases.md                             # UC-001, ...
    constraints/
      implementation-constraints.md            # IC-001, ... — hard boundaries
    decisions/
      DECISIONS.md                             # ADR-001, ... — why, not what
    bugs/
      BUG-LOG.md                               # BUG-001, ... — report → root cause → fix
    tasks/
      TASK-LOG.md                              # TASK-001, ... — scoped maintenance/engineering work
    features/
      FEATURE-LOG.md                           # FEAT-001, ... — accepted features, Planned → Done
    deep-dives/
      README.md                                # convention note; one file per investigation
  ai-plans/
    _template-plan.md                          # shape every generated feature plan follows
    _template-bugfix.md                        # shape every generated bugfix plan follows
    _template-task.md                          # shape every generated task plan follows
  .claude/
    commands/
      init-planning.md      # /init-planning   — first-time interview & doc seeding
      new-feature.md           # /new-feature     — log an accepted feature as FEAT-###
      plan-feature.md        # /plan-feature    — requirements → phased plan
      features.md              # /features        — feature board; change a feature's status
      fix-bug.md              # /fix-bug         — log a bug, find root cause, plan the fix
      deep-dive.md             # /deep-dive       — read-only code investigation, saved findings
      new-requirement.md     # /new-requirement — add an FR/NFR/UC/IC by interview
      plan-task.md             # /plan-task       — log a maintenance/engineering task, draft a plan
      trace.md                # /trace           — find every reference to an ID
      audit-plan.md           # /audit-plan      — check a plan's citations, report only
    agents/
      requirements-reviewer.md  # subagent that reviews docs for vague/untestable language
    settings.json            # example permission scaffold — verify against current docs
```

Two more layers are installed on request:

```
platforms/          # → .claude/rules/<platform>/ (-p): one folder per language, build
  cpp/ cmake/       #   system, or board, each an always-on platform.md plus rules
  autotools/        #   that load only for matching files
  python/ java/ platformio/
examples/           # → .claude/rules/project.md + project/ (-e): filled-in project
  bes/              #   layers for real repos
```

The rest of this repo is not installed into a project:

```
scripts/
  link-swe-claude.sh  # installs template/ into an existing repo
CLAUDE.md           # how to develop this template (not the one projects get)
ai-docs/, ai-plans/ # this repo's own requirements, task logs, and plans
```

Every requirement, use case, and constraint gets a stable ID (`FR-001`, `NFR-014`,
`UC-003`, `IC-002`). Plans in `ai-plans/` cite those IDs on every phase. `/trace` and
`/audit-plan` exist so that "does anything actually cover this?" and "did this plan
wander off scope?" are one command away instead of a manual grep.

**Bugs get a parallel ID space, `BUG-###`, deliberately not folded into the FR/NFR/UC
shape.** A bug isn't new capability satisfying a requirement — it's existing behavior
deviating from one (or from something that was never written down in the first
place). `/fix-bug` logs it, investigates root cause read-only, and drafts a bugfix
plan with regression risk and verification steps instead of delivery phases.

**Tasks get a third parallel ID space, `TASK-###`.** Not new capability like an FR,
not a correction like a bug — scoped engineering work such as dependency bumps,
removing dead compile-time directives, or retrofitting tests onto code that predates
them. `/plan-task` logs it and drafts a plan that emphasizes scope (exactly what's
in, what's explicitly out) and how completeness gets checked, since this kind of
task tends to fail quietly — a few instances missed — rather than loudly like a
broken build.

**Features get a fourth ID space, `FEAT-###`, for tracking what's planned, in flight,
and done.** A `FEAT` doesn't state behavior itself. It groups the FR/NFR/UC IDs one
feature delivers and links the plan that builds it. `/new-feature` logs an accepted
feature as `Planned`, and only if real requirements back it. `/plan-feature FEAT-###`
plans it. `/features` shows the board and moves a feature through `In Progress` to
`Done` (or `Won't Do` / `Superseded`). On `Done`, it marks the feature's FRs
`Implemented`. Proposed features, meaning ideas not yet accepted, deliberately stay
outside the repo in whatever tracker the project uses. A `FEAT` entry's `Origin:`
links back to one.

**GitHub Issues linking is optional and one-way.** If "Issue tracker" in a project's
`.claude/rules/project.md` is `github OWNER/REPO`, `/fix-bug #N` and
`/new-feature #N` import an issue into a new `BUG` or `FEAT` entry, and new entries
can be mirrored out as `[BUG-007] …` issues. The entry records the link as
`GitHub: owner/repo#N`. The repo log stays the source of truth: PRs say `Refs #N`,
never `Fixes`, and an issue is closed only when its entry reaches a final status and
the user agrees. Every GitHub write is confirmed. `TASK` entries and GitHub Projects
aren't linked.

**`/deep-dive` is a standalone, read-only investigation command** for understanding
existing code — onboarding to an unfamiliar module, answering "how does X work,"
or checking whether the code still matches what the requirement docs claim. Findings
get saved to `ai-docs/deep-dives/` so the same investigation doesn't happen twice.
`/plan-feature` and `/fix-bug` both hand off to it when what they need is more than a
quick read-only look.

## How a project's instructions are layered

| Layer | Where it lives in the project | Comes from | Edited per project? |
|---|---|---|---|
| **Process** — IDs, commands, branch and work-log rules | `CLAUDE.md` | `template/CLAUDE.md` (linked) | No |
| **Platform** — language, build system, board | `.claude/rules/<platform>/` | `platforms/<platform>/` (copied) | No; record choices in `project.md` |
| **Project** — what this repo is, its platform choices and quirks | `.claude/rules/project.md`, `.claude/rules/project/` | `template/project.md` or `examples/<name>/` (copied) | Yes — this is the file to fill in |

Rule files without `paths:` frontmatter (each `platform.md` and `project.md`) load
every session; the rest load only when Claude reads or edits a matching file. Where a
platform rule and `project.md` disagree, `project.md` wins.

## Using this as a template

**Option A — link into an existing repo (recommended).**

```bash
scripts/link-swe-claude.sh -n -p cpp -p cmake /path/to/project   # dry run
scripts/link-swe-claude.sh -p cpp -p cmake /path/to/project
```

This links `template/CLAUDE.md` and the commands and agents into the project, so
updates in swe-claude reach every project that uses it, and copies everything the
project owns: `settings.json`, `project.md`, the platforms named with `-p`
(repeatable), and `ai-docs/` and `ai-plans/`. `-e bes` starts the project layer from
`examples/bes/` instead of the blank `project.md`. Nothing that already exists is
overwritten: an existing `CLAUDE.md` is moved to `CLAUDE.md.orig`, and an existing
`project.md`, platform folder, `ai-docs`, or `ai-plans` is left alone. The installed
names are added to the project's `.git/info/exclude`. Rule files are copied rather
than linked because Claude Code ignores `paths:` scoping on rule files that link
outside the project.

**Option B — copy into an existing repo.** Copy `template/CLAUDE.md`,
`template/ai-docs/`, `template/ai-plans/`, and `template/.claude/` into the repo's
root; copy `template/project.md` to `.claude/rules/project.md`, and each platform you
want from `platforms/` to `.claude/rules/<platform>/`. If the repo already has a
`CLAUDE.md` or `.claude/settings.json`, merge rather than overwrite.

Either way, run `/init-planning` afterward. It fills in `project.md` (including each
platform's choices) and seeds the requirement docs from the existing codebase and an
interview, rather than starting from blank tables.

## First steps in a new project

1. Fill in `.claude/rules/project.md` — the placeholders and each installed
   platform's "Choices this platform needs" — or run `/init-planning` and let the
   interview do it. Don't edit `CLAUDE.md`; it's shared.
2. Delete the `_EXAMPLE_` rows in each `ai-docs/requirements/*.md` and
   `ai-docs/constraints/*.md` file once you've seen the format — they're there to show
   the table shape, not to be real requirements.
3. Run `/new-requirement` a few times to populate real FRs/NFRs/UCs/ICs, or `/init-
   planning` to do it as one interview.
4. Run `/plan-feature <something>` and check that the plan it writes to `ai-plans/`
   actually cites the IDs you just wrote.

## Design choices worth knowing about

- **IDs are never renumbered or reused.** A dropped requirement is marked
  `Superseded` or `Deprecated`, not deleted — otherwise a plan written last month
  cites an ID that silently means something else now.
- **Claude is instructed not to invent requirements.** If you ask for a feature with
  no backing FR/UC, `/plan-feature` will say so and offer `/new-requirement` rather
  than writing a plausible-sounding one and treating it as fact.
- **`/trace` and `/audit-plan` only report — they never edit.** Traceability checks
  that silently "fix" things by rewriting docs are how requirements quietly drift
  from what was actually agreed.
- **`.claude/settings.json` is an illustrative starting point**, not a verified
  current schema — Claude Code's settings format can change; check
  https://docs.claude.com/en/docs/claude-code/overview before relying on it.

## License

MIT — use it, change it, ship it.
