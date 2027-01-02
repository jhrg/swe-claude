# CLAUDE.md — swe-claude (developing the template)

This repo is a **template**: a requirements-driven planning setup for Claude Code
(FR/NFR/UC/IC/ADR/BUG/TASK/FEAT IDs, slash commands, plan templates) that gets
installed into *other* repos. This file is about maintaining that template. The
`CLAUDE.md` a target repo receives is `template/CLAUDE.md`. Don't confuse the two.

## Layout

| Path | Role |
|---|---|
| `template/` | **The payload.** What every target repo receives. |
| `template/CLAUDE.md` | The *process* layer: linked as the target's `CLAUDE.md`, the same in every repo, no placeholders |
| `template/project.md` | The *project* layer's blank: copied to the target's `.claude/rules/project.md` (has `{{PLACEHOLDERS}}`) |
| `template/.claude/` | Commands, `requirements-reviewer` agent, generic `settings.json` |
| `template/ai-docs/` | Blank requirement/log files: only `_EXAMPLE_` / `*-EXAMPLE` entries |
| `template/ai-plans/` | Only the `_template-*.md` plan shapes |
| `platforms/<name>/` | The *platform* layer: per language/build system/board, copied to `.claude/rules/<name>/` (`-p`). An always-on `platform.md` plus `paths:`-scoped detail; no placeholders |
| `examples/<name>/` | Filled-in project layers for real repos (`project.md` + `rules/`), copied with `-e` |
| `scripts/link-swe-claude.sh` | Installs into a target: links `CLAUDE.md`, `.claude/commands`, `.claude/agents`; copies `settings.json`, rules, `ai-docs`, `ai-plans` |
| `ai-docs/`, `ai-plans/` | **This repo's own** requirements, TASK/BUG/FEAT logs, and plans. Never shipped. |
| `.claude/` | Symlinks into `template/.claude/` (commands, agents, settings), so the commands under development run here |
| `docs/` | User docs for swe-claude (`HOWTO.md`, linked from `README.md`). Never shipped. |
| `Claude-outputs/` | Scratch reports and audits. Never shipped. |

`ai-plans/_template-*.md` are symlinks to `template/ai-plans/`, so the commands find
them when run in this repo.

## Rules for changing the template

- Edits to what targets receive go under `template/`, `platforms/`, or `examples/`. Work
  records about *this* repo go in the root `ai-docs/` and `ai-plans/`, never in
  `template/ai-docs/` — that directory must keep only example entries.
- Keep each layer in its place: nothing language- or project-specific in
  `template/`; nothing project-specific in `platforms/` (a per-project choice
  becomes an entry under "Choices this platform needs" in that `platform.md`, never
  a `{{placeholder}}`); an example under `examples/` holds only what its repo adds
  on top of its platforms.
- Platform rule files need valid `paths:` frontmatter (a YAML list of quoted
  globs). If it doesn't parse, Claude Code loads the file every session.
- The commands are the template's real logic. Paths they mention (`ai-docs/...`,
  `ai-plans/...`, `CLAUDE.md`) are paths **in the target**, so they don't change
  with this repo's layout.
- When you add, rename, or change a command, ID type, or template file, check
  everything that describes it and keep them in step:
  - the command table and ID conventions in `template/CLAUDE.md`
  - `template/project.md` and `/init-planning`, which fills it in
  - the file tree and descriptions in `README.md`
  - cross-references between commands in `template/.claude/commands/`
  - `scripts/link-swe-claude.sh`, if what gets installed changes
- `template/.claude/settings.json` is a starting point, not a verified schema;
  check current Claude Code docs before relying on a field.

## Testing a change

Install into a scratch repo and exercise the commands there:

```bash
mkdir -p /tmp/swe-test && git -C /tmp/swe-test init -q
scripts/link-swe-claude.sh -n -p cpp -p cmake /tmp/swe-test   # dry run first
scripts/link-swe-claude.sh -p cpp -p cmake /tmp/swe-test
```

Commands, agents, and `CLAUDE.md` are linked, so edits to them take effect there at
once. Everything else is copied: delete and re-install the scratch repo to pick up
changes to rules, `project.md`, `ai-docs/`, or `ai-plans/`. To see which rule files
load, start `claude` there and run `/context`, before and after reading a file a
scoped rule matches. Use a folder outside any Claude session scratchpad: Claude Code
won't load `CLAUDE.md` or rules from one.

## Working on this repo

This repo plans its own changes with its own tools: log template work with
`/plan-task` (or `/fix-bug`) into the root `ai-docs/` and `ai-plans/`, follow the
ID, "don't invent", and work-log rules in `template/CLAUDE.md`, and keep plans'
work logs current (`date '+%F %H:%M %Z'` for stamps — never guess).

- Run `git status` first. If the tree is dirty, ask whether to commit, stash, or
  discard before starting.
- One branch per item, named `jhrg/<slug>`. Never work directly on `main`.
- **Always ask before creating or switching branches**, and confirm the name.
