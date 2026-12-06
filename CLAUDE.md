# CLAUDE.md — swe-claude (developing the template)

This repo is a **template**: a requirements-driven planning setup for Claude Code
(FR/NFR/UC/IC/ADR/BUG/TASK/FEAT IDs, slash commands, plan templates) that gets
installed into *other* repos. This file is about maintaining that template. The
`CLAUDE.md` a target repo receives is `template/CLAUDE.md`. Don't confuse the two.

## Layout

| Path | Role |
|---|---|
| `template/` | **The payload.** Exactly what a target repo receives. |
| `template/CLAUDE.md` | Becomes the target's `CLAUDE.md` (has `{{PLACEHOLDERS}}`) |
| `template/.claude/` | Commands, `requirements-reviewer` agent, generic `settings.json` |
| `template/ai-docs/` | Blank requirement/log files: only `_EXAMPLE_` / `*-EXAMPLE` entries |
| `template/ai-plans/` | Only the `_template-*.md` plan shapes |
| `conventions/` | Optional language snippets for a target's Conventions section |
| `conventions/bes/` | A filled-in project variant: `CLAUDE.md` plus its `.claude/rules/` files |
| `scripts/link-swe-claude.sh` | Installs `template/` into a target (links `.claude` and `CLAUDE.md`, copies `ai-docs`/`ai-plans`) |
| `ai-docs/`, `ai-plans/` | **This repo's own** requirements, TASK/BUG/FEAT logs, and plans. Never shipped. |
| `.claude/` | Symlinks into `template/.claude/`, so the commands under development run here |
| `Claude-outputs/` | Scratch reports and audits. Never shipped. |

`ai-plans/_template-*.md` are symlinks to `template/ai-plans/`, so the commands find
them when run in this repo.

## Rules for changing the template

- Edits to what targets receive go under `template/` (or `conventions/`). Work
  records about *this* repo go in the root `ai-docs/` and `ai-plans/`, never in
  `template/ai-docs/` — that directory must keep only example entries.
- Keep the payload generic: nothing project-specific (paths, languages, build
  systems) in `template/`. Project-specific material goes under `conventions/`.
- The commands are the template's real logic. Paths they mention (`ai-docs/...`,
  `ai-plans/...`, `CLAUDE.md`) are paths **in the target**, so they don't change
  with this repo's layout.
- When you add, rename, or change a command, ID type, or template file, check
  everything that describes it and keep them in step:
  - the command table and ID conventions in `template/CLAUDE.md`
  - the shared sections of `conventions/bes/CLAUDE.md`, which duplicate them
  - the file tree and descriptions in `README.md`
  - cross-references between commands in `template/.claude/commands/`
  - `scripts/link-swe-claude.sh`, if what gets installed changes
- `template/.claude/settings.json` is a starting point, not a verified schema;
  check current Claude Code docs before relying on a field.

## Testing a change

Install into a scratch repo and exercise the commands there:

```bash
mkdir -p /tmp/swe-test && git -C /tmp/swe-test init -q
scripts/link-swe-claude.sh -n /tmp/swe-test   # dry run first
scripts/link-swe-claude.sh /tmp/swe-test
```

Because `.claude` in a target is a symlink, command edits take effect there at once.
`ai-docs/` and `ai-plans/` are copied, so delete and re-install the scratch repo to
pick up changes to those.

## Working on this repo

This repo plans its own changes with its own tools: log template work with
`/plan-task` (or `/fix-bug`) into the root `ai-docs/` and `ai-plans/`, follow the
ID, "don't invent", and work-log rules in `template/CLAUDE.md`, and keep plans'
work logs current (`date '+%F %H:%M %Z'` for stamps — never guess).

- Run `git status` first. If the tree is dirty, ask whether to commit, stash, or
  discard before starting.
- One branch per item, named `jhrg/<slug>`. Never work directly on `main`.
- **Always ask before creating or switching branches**, and confirm the name.
