# Task Plan: Split the target CLAUDE.md into process, platform, and project layers

**Task:** TASK-002
**Status:** Draft
**Created:** 2026-12-05

## Summary

Stop customizing a target repo by editing (or forking) its `CLAUDE.md`. Keep
`template/CLAUDE.md` as a shared, never-edited *process* layer, and put the two kinds
of customization in the target's `.claude/rules/`: a *platform* layer installed from
`conventions/<platform>/` (C++14, CMake, Autotools, Python, Java, PlatformIO, ...),
and a *project* layer in the target's own `.claude/rules/project.md` (name,
description, repo quirks such as test layout or supporting several build tools).

## Motivation

- All customization currently goes through one `{{CONVENTIONS}}` placeholder, mixing
  "what C++14 code looks like" with "how this repo's tests are laid out".
- In a linked install the target's `CLAUDE.md` is a symlink into swe-claude, so it
  can't be edited per project. BES works around that with `conventions/bes/CLAUDE.md`,
  a full copy whose shared sections (lines 1–139) must be kept in step by hand.
- The target's `.claude` is also a symlink, so per-project rules (the two BES
  `.claude/rules` files) have nowhere to go.

## Related requirements / constraints

None — this repo's requirement docs hold only template placeholders.

**Claude Code behavior this design relies on** (from https://code.claude.com/docs/en/memory,
checked 2026-12-05):

- `.claude/rules/**/*.md` is scanned recursively. A rule without `paths:` frontmatter
  loads at launch with the same priority as `.claude/CLAUDE.md`; a rule with `paths:`
  loads when Claude reads or edits a matching file. Bad YAML makes a scoped rule load
  every session.
- Symlinks in `.claude/rules/` are followed, **but** a link whose target is outside
  the working directory is treated like an external import: it needs a one-time
  approval, and even then *only rules without `paths:` load*. So platform rules
  linked from swe-claude would lose their path scoping. → Platform rules are
  **copied** into the target, not linked.
- The docs don't say whether `.claude/commands` and `.claude/agents` may be symlinks
  to a directory outside the project. Phase 0 tests it.

## Scope

**In scope:**

1. `template/CLAUDE.md` — remove `{{PROJECT_NAME}}`, `{{ONE_LINE_DESCRIPTION}}`, and
   `{{CONVENTIONS}}`; the title and intro become generic; the `## Conventions`
   section becomes a short pointer to `.claude/rules/project.md` and the platform
   rules. Nothing else in the file changes.
2. New `template/project.md` — the project layer, installed as the target's
   `.claude/rules/project.md` (no `paths:`, so always loaded). Sections: name and
   one-line description, feature proposals (moved from `CLAUDE.md`), **platform
   choices** (the per-project values lifted out of the platform snippets — see 3),
   and repo quirks (test layout, multiple build tools, generated files, ...). Notes
   that path-scoped project rules go in `.claude/rules/project/*.md`.
3. Restructure the five snippets into platform folders, each with an unconditional
   `platform.md` (short essentials) plus path-scoped rule files where a section only
   matters for certain files (tests, build files):

   | Old file | New platform folders |
   |---|---|
   | `cpp-conventions.md` | `cpp/` (language, style, portability) + `cmake/` (build, CTest) |
   | `cpp-conventions-autotools.md` | `cpp/` (shared with above) + `autotools/` (build, CppUnit/Autotest) |
   | `python-conventions.md` | `python/` |
   | `java-conventions.md` | `java/` (Maven and Gradle stay together) |
   | `arduino-platformio-conventions.md` | `platformio/` |

   The 37 `{{...}}` placeholders in these files are per-project choices; they move
   into `project.md`'s platform-choices section, and the platform files refer to
   them by name ("the test framework named in project.md") so platform files carry
   no placeholders and can be refreshed from swe-claude.
4. `conventions/bes/` — becomes an example of the project layer: `project.md`
   (BES description, architecture, BES-specific build/test essentials and error
   classes, from today's `conventions/bes/CLAUDE.md` lines 140+) plus `rules/`.
   `rules/build-autotools.md` is split: generic Autotools content goes to
   `conventions/autotools/`, BES-specific paths stay. `rules/testing.md` stays (it
   names BES paths). `conventions/bes/CLAUDE.md` is deleted.
5. `scripts/link-swe-claude.sh`:
   - The target's `.claude` becomes a real directory: `commands/` and `agents/` are
     symlinked into it; `settings.json` is copied if absent.
   - New repeatable `-p PLATFORM` copies `conventions/PLATFORM/` to
     `.claude/rules/PLATFORM/`.
   - `template/project.md` is copied to `.claude/rules/project.md` if absent; never
     overwritten.
   - `-c` is removed (there are no more CLAUDE.md variants). A `CLAUDE.md` link to
     any other swe-claude file is re-pointed to `template/CLAUDE.md`.
   - Migration: a `.claude` that is a symlink into swe-claude is replaced by the
     real-directory layout.
   - Git excludes: `.claude/commands`, `.claude/agents`, and `CLAUDE.md` are always
     excluded; whether `.claude/rules/` and `ai-docs/`/`ai-plans/` are excluded is
     open question 3.
6. `/init-planning` — fills in `.claude/rules/project.md` instead of `CLAUDE.md`'s
   placeholders, asks which platforms apply (and tells the user to run the script's
   `-p` if they aren't installed), and fills the platform choices.
7. References to "Conventions in CLAUDE.md": `template/.claude/commands/new-feature.md:10`
   and `template/ai-docs/features/FEATURE-LOG.md:4` → `.claude/rules/project.md`.
8. Docs: `README.md` (tree, install options, customization), root `CLAUDE.md`
   (layout table, keep-in-step list), `conventions/README`.

**Out of scope:**

- New platforms or new content beyond what the five snippets already say.
- Changes to command logic other than item 6 and the references in item 7.
- A refresh/update mode for already-installed platform rules (open question 2).
- Windows (symlinks checked out as text).
- Real BES requirement docs or BES's own `ai-docs/`.

## Approach

**Phase 0 — check the unknowns (before any edits).** In a scratch repo, make
`.claude/commands` and `.claude/agents` symlinks to swe-claude's template, start
`claude`, and confirm the commands and the `requirements-reviewer` agent are listed
and no approval prompt appears. Copy one scoped rule into `.claude/rules/` and confirm
with `/context` that it loads only after reading a matching file. If linked commands
don't work, stop and revise item 5 (copy them instead, plus a refresh option).

**Phase 1 — process and project layers.** Items 1, 2, 7.

**Phase 2 — platform layer.** Item 3, one snippet at a time. Before starting, record
each snippet's `###` headings (31 in all, from `grep -n '^###' conventions/*.md`) and
each placeholder (`grep -on '{{[^}]*' conventions/*.md`, 37). Check off every heading
as it lands in a platform file and every placeholder as it lands in `project.md`.

**Phase 3 — BES example.** Item 4. Check that every line of
`conventions/bes/CLAUDE.md` after the shared block maps to `bes/project.md`, a
platform file, or is deliberately dropped (listed in the work log).

**Phase 4 — install script.** Item 5.

**Phase 5 — `/init-planning` and docs.** Items 6, 8.

**Completeness checks:**

- `grep -c '{{' template/CLAUDE.md` → 0.
- `grep -rn '{{' conventions/` → 0 outside `bes/` (platform files carry no placeholders).
- `grep -rn 'CONVENTIONS\|conventions/bes/CLAUDE\|-c conventions' --exclude-dir=.git .`
  → only history (TASK-001 plan, this plan's work log).
- The heading and placeholder checklists from Phase 2 are fully checked off.

## Verification

- Script: dry run, real install, re-run (idempotent), migration from the
  `jhrg/re-org` layout (`.claude` symlink, `CLAUDE.md` → `conventions/bes/CLAUDE.md`),
  bad arguments — the same matrix used for the reorg.
- Scratch installs of `-p cpp -p cmake`, `-p cpp -p autotools` plus the BES example,
  and `-p python`: in each, start `claude`, check `/context` for `CLAUDE.md`,
  `project.md`, and the unconditional `platform.md` files; open a test file and check
  the scoped testing rule loads; run `/init-planning` far enough to see it targets
  `project.md`.
- `diff` the BES result (template `CLAUDE.md` + cpp + autotools + bes project) against
  old `conventions/bes/CLAUDE.md` by eye: nothing BES-specific lost.

## Risks

- **Copied platform rules drift** from swe-claude after install. Mitigated only by
  open question 2.
- **Context size:** several unconditional platform files plus `project.md` load every
  session. Keep each `platform.md` short and push detail into scoped rules.
- **A YAML mistake in `paths:`** silently turns a scoped rule into an always-loaded one;
  Phase 0/verification checks `/context`.
- **Undocumented symlinked commands/agents** may behave differently across Claude
  Code versions — Phase 0.
- Existing installs on the old layout need the migration path; none were found under
  `~/src` (depth 4), so the risk is low.

## Open questions

1. **Category** — logged as "Other — template structure"; not confirmed.
2. **Updating installed platform rules:** they're copied, so swe-claude improvements
   don't reach existing targets. Add a `-u` (overwrite platform folders, never
   `project.md`) now, or later as its own task? Doesn't block Phases 0–3.
3. **Git exclusion:** should `.claude/rules/`, `ai-docs/`, and `ai-plans/` stay in
   the target's `.git/info/exclude` (private to you, as today) or be meant for
   committing (shared with the target's other developers)? Blocks Phase 4.
4. **Installing a project example like BES:** a script flag (e.g. `-e bes` copying
   `conventions/bes/` into `.claude/rules/`), or copy by hand? Blocks Phase 4.
5. **Naming:** keep `conventions/`, or rename to `platforms/` now that it holds
   platform folders plus project examples? Blocks Phase 2.

## Work log

### 2026-12-05 22:19 MST — Plan created

**Prompt:**

> One thing that  should change - it might be a task - is to make the template
> CLAUDE.md easy to customize in two ways. It will to be specific for a given
> programming language or platform (eg. C++-14, platformio, ...) and it will need to
> be specific for a give repo (e.g., quicks about writing tests, supporting multiple
> build tools, ...)

followed, after a proposed three-layer design, by:

> Yes, plan it

Created branch `jhrg/claude-md-layers` from `jhrg/re-org`, logged TASK-002, checked
the Claude Code memory docs (symlinked rules outside the project lose `paths:`
scoping, so platform rules are copied), inventoried the snippets' headings and
placeholders, and drafted this plan. Nothing implemented.
