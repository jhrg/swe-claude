# swe-claude

swe-claude is a Claude Code setup for **requirements-driven planning**. You keep a
project's functional requirements, non-functional requirements, use cases, and
implementation constraints as markdown, each with a stable ID (`FR-001`, `NFR-002`,
`UC-003`, `IC-004`). Before Claude plans a feature, a bug fix, or a maintenance task,
it reads those files, and the plan it writes cites the ID behind each step. That
way a plan can be checked against what was agreed, rather than against what came up
in one conversation.

You install it into an existing repo with one script. It adds a shared `CLAUDE.md`,
ten slash commands, plan templates, blank requirement and log files, and optional
rules for C++, CMake, Autotools, Python, Java, and PlatformIO.

**To use it day to day, see the [HowTo](docs/HOWTO.md).** This page covers what
it is and how to set it up.

## Where it came from

swe-claude was started in August 2026. swe-claude is intended to provide a
traditional software engineering framework for project management which can be
used by agentic AI systems. It's a companion to
[claude-config-public](https://github.com/OPENDAP/claude-config-public), which
handles a slightly different problem: conducting a scientific research project
such that it can be worked in stages with fairly long gaps in time between those
stages. This involves planning, performing and verifying the research work.
swe-claude handles a similar problem, but for software development: *before
Claude plans a change, has it read what we agreed the system should do, and does
the plan say which requirement each step satisfies?*

## What a repo gets

A repo's instructions come in three layers:

| Layer | Holds | Installed to | Comes from | Edit it? |
|---|---|---|---|---|
| **Process** | ID rules, commands, branch and work-log rules | `CLAUDE.md` | `template/CLAUDE.md` (linked) | No; shared by every repo |
| **Platform** | Conventions for a language, build system, or board | `.claude/rules/<platform>/` | `platforms/<platform>/` (copied) | No; record your choices in `project.md` |
| **Project** | What the repo is, its platform choices and quirks | `.claude/rules/project.md`, `.claude/rules/project/` | `template/project.md` or `examples/<name>/` (copied) | Yes |

Rule files without `paths:` frontmatter (each `platform.md`, and `project.md`) load
in every session. The rest load only when Claude reads or edits a file they match.
Where a platform rule and `project.md` disagree, `project.md` wins.

The repo also gets:

```
.claude/commands/        # the slash commands (linked)
.claude/agents/          # requirements-reviewer subagent (linked)
.claude/settings.json    # example permissions (copied)
ai-docs/                 # requirements, constraints, decisions, and the
  requirements/          #   FEAT, BUG, and TASK logs (copied; the repo owns them)
  constraints/
  decisions/
  features/ bugs/ tasks/
  deep-dives/
ai-plans/                # plan templates; plans are written here (copied)
```

The commands:

| Command | Does |
|---|---|
| `/init-planning` | First-time interview: fills in `project.md` and seeds the requirement docs |
| `/new-requirement` | Adds an FR, NFR, UC, or IC |
| `/new-feature` | Logs an accepted feature as `FEAT-###` |
| `/plan-feature` | Writes a feature plan that cites requirement IDs |
| `/features` | Shows the feature board; changes a feature's status |
| `/fix-bug` | Logs a bug, finds its root cause, plans the fix |
| `/plan-task` | Logs a maintenance task and plans it |
| `/deep-dive` | Investigates code read-only and saves the findings |
| `/trace` | Finds every reference to an ID |
| `/audit-plan` | Checks a plan's citations |

The [HowTo](docs/HOWTO.md) explains how they fit together.

## Set up an existing repo

You need Claude Code, a clone of this repo, and bash (macOS's bash 3.2 works).

1. **Pick your platforms.** List them with `ls platforms/`: `cpp`, `cmake`,
   `autotools`, `python`, `java`, `platformio`. Pair `cpp` with `cmake` or
   `autotools`; use `platformio` instead of `cpp` for Arduino boards. See
   [platforms/README](platforms/README).
2. **Dry run** to see what would change:

   ```bash
   scripts/link-swe-claude.sh -n -p cpp -p cmake /path/to/repo
   ```

3. **Install:**

   ```bash
   scripts/link-swe-claude.sh -p cpp -p cmake /path/to/repo
   ```

   Add `-e bes` to start the project layer from `examples/bes/` instead of the
   blank `project.md`.

4. **Run `/init-planning`** in Claude Code from the repo. It interviews you and
   fills in `.claude/rules/project.md` (project description, platform choices,
   build and test commands, branch naming, issue tracker) and the first
   requirements. It uses the code only as context for its questions. It doesn't
   turn what the code does into requirements.
5. **Delete the `_EXAMPLE_` entries** in `ai-docs/` that `/init-planning` left. They
   only show the format.

What the script does:

- **Links** `CLAUDE.md`, `.claude/commands`, and `.claude/agents` to this clone, so
  updating swe-claude updates every repo that uses it.
- **Copies** everything the repo owns: `settings.json`, `project.md`, each `-p`
  platform, `ai-docs/`, and `ai-plans/`. Rule files are copied, not linked, because
  Claude Code ignores `paths:` scoping on rule files that link outside the project.
- **Overwrites nothing.** An existing `CLAUDE.md` is moved to `CLAUDE.md.orig`;
  merge anything you still need from it into `project.md`. An existing
  `project.md`, platform folder, `ai-docs/`, or `ai-plans/` is left alone. Re-running
  the script is safe.
- **Keeps git quiet.** Everything it installs is added to the repo's
  `.git/info/exclude`, so it's private to your checkout. To share the requirements
  and plans with your team, remove `/ai-docs` and `/ai-plans` from that file and
  commit them.

**Without the script:** copy `template/CLAUDE.md`, `template/ai-docs/`,
`template/ai-plans/`, and `template/.claude/` to the repo's root; copy
`template/project.md` to `.claude/rules/project.md`; and copy each platform you
want from `platforms/` to `.claude/rules/<platform>/`. Merge with an existing
`CLAUDE.md` or `.claude/settings.json` rather than overwriting it. Copied files
don't pick up later changes to swe-claude.

## Set up a new repo

Create the repo first, then install as above:

```bash
mkdir myproject && git -C myproject init
scripts/link-swe-claude.sh -p python myproject
```

Then run `/init-planning`. With no code to look at, it works from the interview
alone. Before any code is written is a good time to pin down the first requirements
and constraints, since every later plan will cite them.

## Keeping up to date

- `git pull` in this clone updates the linked files (`CLAUDE.md`, the commands, the
  agent) in every repo at once.
- Copied files don't change. To pick up a newer platform layer, delete
  `.claude/rules/<platform>/` in your repo and re-run the script with that `-p`.
- Your `project.md`, `ai-docs/`, and `ai-plans/` are never touched again.

## Design choices

- **IDs are never renumbered or reused.** A dropped requirement is marked
  `Deprecated` or `Superseded by …`, so a plan from last month never cites an ID
  that now means something else.
- **Claude doesn't invent requirements.** A feature with nothing behind it gets
  "there's no requirement for this; add one?", not a plausible requirement written
  on the spot.
- **You decide when work is done.** Claude plans and implements, but only you mark
  a feature `Done` or a bug `Fixed`.
- **Checks only report.** `/trace`, `/audit-plan`, and the `requirements-reviewer`
  agent never edit. A check that quietly fixes the docs is how they drift from what
  was agreed.
- **The repo's logs are the source of truth.** GitHub Issues can be linked to bug,
  feature, and task entries, but status flows from the log to the issue, never back.
- **`settings.json` is a starting point,** not a checked schema. Check the
  [Claude Code docs](https://docs.claude.com/en/docs/claude-code/overview) before
  relying on a field.

## Working on swe-claude itself

This repo's own `CLAUDE.md` describes how to change the template and test a change
in a scratch repo. `ai-docs/` and `ai-plans/` at the root hold this repo's own task
logs and plans; they aren't installed anywhere.

## License

MIT. Use it, change it, ship it.
