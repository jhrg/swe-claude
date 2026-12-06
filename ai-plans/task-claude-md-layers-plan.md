# Task Plan: Split the target CLAUDE.md into process, platform, and project layers

**Task:** TASK-002
**Status:** Done
**Created:** 2026-12-05

## Summary

Stop customizing a target repo by editing (or forking) its `CLAUDE.md`. Keep
`template/CLAUDE.md` as a shared, never-edited *process* layer, and put the two kinds
of customization in the target's `.claude/rules/`: a *platform* layer installed from
`platforms/<name>/` (C++14, CMake, Autotools, Python, Java, PlatformIO, ...),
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
3. Split `conventions/` by layer: `platforms/` for the platform layer and
   `examples/` for project-layer examples (`conventions/` and its README go away;
   each new folder gets a short README). Restructure the five snippets into
   `platforms/<name>/` folders, each with an unconditional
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
4. `conventions/bes/` → `examples/bes/`, an example of the project layer: `project.md`
   (BES description, architecture, BES-specific build/test essentials and error
   classes, from today's `conventions/bes/CLAUDE.md` lines 140+) plus `rules/`.
   `rules/build-autotools.md` is split: generic Autotools content goes to
   `platforms/autotools/`, BES-specific paths stay. `rules/testing.md` stays (it
   names BES paths). `conventions/bes/CLAUDE.md` is deleted.
5. `scripts/link-swe-claude.sh`:
   - The target's `.claude` becomes a real directory: `commands/` and `agents/` are
     symlinked into it; `settings.json` is copied if absent.
   - New repeatable `-p PLATFORM` copies `platforms/PLATFORM/` to
     `.claude/rules/PLATFORM/`.
   - New `-e EXAMPLE` copies `examples/EXAMPLE/rules/` to `.claude/rules/project/`
     and `examples/EXAMPLE/project.md` to `.claude/rules/project.md` (only if the
     target has none; otherwise report it and leave it alone).
   - `template/project.md` is copied to `.claude/rules/project.md` if absent; never
     overwritten.
   - `-c` is removed (there are no more CLAUDE.md variants). A `CLAUDE.md` link to
     any other swe-claude file is re-pointed to `template/CLAUDE.md`.
   - Migration: a `.claude` that is a symlink into swe-claude is replaced by the
     real-directory layout.
   - Git excludes stay as today: everything installed is private to the user. With
     `.claude` now a real directory, the script excludes `/.claude`, `/ai-docs`,
     `/ai-plans`, `/CLAUDE.md`, and `/CLAUDE.md.orig` (decided 2026-12-05).
6. `/init-planning` — fills in `.claude/rules/project.md` instead of `CLAUDE.md`'s
   placeholders, asks which platforms apply (and tells the user to run the script's
   `-p` if they aren't installed), and fills the platform choices.
7. References to "Conventions in CLAUDE.md": `template/.claude/commands/new-feature.md:10`
   and `template/ai-docs/features/FEATURE-LOG.md:4` → `.claude/rules/project.md`.
8. Docs: `README.md` (tree, install options, customization), root `CLAUDE.md`
   (layout table, keep-in-step list), `platforms/README` and `examples/README`.

**Out of scope:**

- New platforms or new content beyond what the five snippets already say.
- Changes to command logic other than item 6 and the references in item 7.
- A refresh/update mode (`-u`) for already-installed platform rules — decided
  2026-12-05 to do it later as its own task.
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
each placeholder (`grep -on '{{[^}]*' conventions/*.md`, 37), before the files move. Check off every heading
as it lands in a platform file and every placeholder as it lands in `project.md`.

**Phase 3 — BES example.** Item 4. Check that every line of
`conventions/bes/CLAUDE.md` after the shared block maps to `bes/project.md`, a
platform file, or is deliberately dropped (listed in the work log).

**Phase 4 — install script.** Item 5.

**Phase 5 — `/init-planning` and docs.** Items 6, 8.

**Completeness checks:**

- `grep -c '{{' template/CLAUDE.md` → 0.
- `grep -rn '{{' platforms/` → 0 (platform files carry no placeholders).
- `grep -rn 'CONVENTIONS\|conventions/' --exclude-dir=.git .`
  → only history (TASK-001 and TASK-002 plans, TASK-LOG).
- The heading and placeholder checklists from Phase 2 are fully checked off.

## Verification

- Script: dry run, real install, re-run (idempotent), migration from the
  `jhrg/re-org` layout (`.claude` symlink, `CLAUDE.md` → `conventions/bes/CLAUDE.md`),
  bad arguments — the same matrix used for the reorg.
- Scratch installs of `-p cpp -p cmake`, `-p cpp -p autotools` plus the BES example,
  (`-e bes`), and `-p python`: in each, start `claude`, check `/context` for `CLAUDE.md`,
  `project.md`, and the unconditional `platform.md` files; open a test file and check
  the scoped testing rule loads; run `/init-planning` far enough to see it targets
  `project.md`.
- `diff` the BES result (template `CLAUDE.md` + cpp + autotools + bes project) against
  old `conventions/bes/CLAUDE.md` by eye: nothing BES-specific lost.

## Risks

- **Copied platform rules drift** from swe-claude after install. Accepted for now; a
  later task adds `-u`.
- **Context size:** several unconditional platform files plus `project.md` load every
  session. Keep each `platform.md` short and push detail into scoped rules.
- **A YAML mistake in `paths:`** silently turns a scoped rule into an always-loaded one;
  Phase 0/verification checks `/context`.
- **Undocumented symlinked commands/agents** may behave differently across Claude
  Code versions — Phase 0.
- Existing installs on the old layout need the migration path; none were found under
  `~/src` (depth 4), so the risk is low.

## Open questions

1. **Category** — logged as "Other — template structure"; not confirmed. Doesn't
   block anything.

Resolved 2026-12-05 (answers from the user):

- Refresh of installed platform rules: **later, as a separate task** — not in TASK-002.
- Git exclusion: **keep everything installed excluded** in the target, as today.
- Installing a project example: **a script flag** (`-e EXAMPLE`).
- Naming: **`platforms/` + `examples/`**, replacing `conventions/`.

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

### 2026-12-05 22:23 MST — Open questions answered

**Prompt:**

> Answer questions first

The user answered four of the five open questions: refresh (`-u`) later as its own
task, keep installed files git-excluded, add an `-e EXAMPLE` flag, and split
`conventions/` into `platforms/` + `examples/`. Updated scope items 3–5 and 8,
out-of-scope, checks, and risks to match. Category is still unconfirmed. Nothing
implemented.

### 2026-12-05 22:26 MST — Phase 0, part 1: linked commands and agents

**Prompt:**

> Start Phase 0

Built a scratch target with `.claude/commands` and `.claude/agents` symlinked to
`template/.claude/` (outside the target), a copied `settings.json`, and test rules
(always-on, `paths: **/*.cpp`, and one symlinked from outside). Ran Claude Code
2.1.335 headless there: the session's init event listed all 10 template commands
and the `requirements-reviewer` agent, so **linked commands and agents work**; item
5's design stands. Rule loading is **not yet verified**: Claude Code skips
`CLAUDE.md` and `.claude/rules` in a session scratchpad (debug log: "not loading
... is in a session's scratchpad"), and the CLI login had expired, so no model call
could check which rules load. Remaining: rerun the rule checks in a test repo
outside the scratchpad, with a working login or interactively via `/context`.

### 2026-12-05 22:30 MST — Phase 0, part 2: rule loading (Phase 0 complete)

**Prompt:**

> Use /tmp, I'll log in

then, after the user signed the CLI back in:

> Logged in

Rebuilt the scratch target at `/tmp/swe-claude-p0` (outside the session scratchpad,
which Claude Code refuses to load `CLAUDE.md`/rules from) with the same layout and
three marker rules. Ran Claude Code 2.1.335 headless (haiku):

- At startup: only the always-on rule's marker was in context, and the symlinked
  `CLAUDE.md` (pointing into swe-claude) was loaded.
- After `Read src/foo.cpp`: the `paths: **/*.cpp` rule's marker appeared too.
- The rule symlinked from outside the target never appeared (no approval is
  possible in a headless run), matching the docs.

Phase 0 is done; the plan's design stands: link `commands/`, `agents/`, and
`CLAUDE.md`; copy platform and project rules into `.claude/rules/`. Next: Phase 1.

### 2026-12-05 22:30 MST — Phase 1: process and project layers

**Prompt:**

> Start Phase 1

- Item 1: `template/CLAUDE.md` has no placeholders left (`grep -c '{{'` → 0). The
  title and intro are generic; `## Conventions` now points to
  `.claude/rules/project.md`, `.claude/rules/project/`, and
  `.claude/rules/<platform>/`, and says `project.md` wins over a platform rule
  when they disagree (new rule, added so the layers have a defined precedence).
- Item 2: new `template/project.md` with the three placeholders moved from
  `CLAUDE.md` plus "Where the code lives", "Platform choices" (one subsection per
  installed platform, answering that platform's "Choices this platform needs" list,
  which Phase 2 adds to each `platform.md`), and "Repo quirks".
- Item 7: `new-feature.md` and `FEATURE-LOG.md` now point to "Feature proposals"
  in `.claude/rules/project.md`.

Known gap until Phase 5: `/init-planning` still tells Claude to fill placeholders in
`CLAUDE.md`. Not changed (outside item 1): `template/CLAUDE.md` still hard-codes
the `jhrg/<slug>` branch naming, which is arguably a project choice.

### 2026-12-05 22:35 MST — Phase 2: platform layer

**Prompt:**

> Start Phase 2

Created `platforms/{cpp,cmake,autotools,python,java,platformio}/`, each with an
always-on `platform.md` (stack, essentials, "Choices this platform needs") and
path-scoped detail files, plus `platforms/README`. Removed the five
`conventions/*-conventions.md` snippets; `conventions/` now holds only `bes/` and
a stub README until Phase 3.

Checklists (recorded before the move):

- **31 `###` headings**, all placed. Shared C++ sections (Language & style were
  byte-identical in both C++ snippets) → `cpp/style.md`, `cpp/portability.md`;
  CMake build/testing → `cmake/build.md`, `cmake/testing.md`; Autotools
  build/testing → `autotools/build.md`, `autotools/testing.md`; Python packaging →
  `python/packaging.md`, language/version-gated/portability/analysis/docs →
  `python/style.md`, testing → `python/testing.md`; Java build → `java/build.md`,
  language/Java 21/portability/analysis/docs → `java/style.md`, testing →
  `java/testing.md`; PlatformIO layout → `platformio/build.md`, language/analysis/
  docs → `platformio/style.md`, testing → `platformio/testing.md`.
- **37 placeholders**: the 5 `{{CONVENTIONS}}` were in the old "paste me" header
  comments and went with them; the other 32 (28 distinct choices) each appear in a
  platform's "Choices this platform needs" list, and the detail files refer to
  `project.md` instead. `grep -rn '{{' platforms/` → 0 outside the README.
- BES-specific content in the Autotools snippet (`besstandalone`, `.bescmd`,
  `modules/common/...`, `BES_DEVELOPER`, Valgrind suppression files, ...) was
  generalized out of `platforms/autotools/`. It is already in
  `conventions/bes/rules/` verbatim, so Phase 3 takes it from there.
- Decision: `platformio/` stands alone (used instead of `cpp/`), because its
  no-exceptions/no-heap rules conflict with `cpp/style.md`.

Verified in `/tmp/swe-claude-p0` with all six platforms copied into
`.claude/rules/` (Claude Code 2.1.335, haiku, headless): at startup exactly the six
`platform.md` files load; after reading `src/foo.cpp`, `cpp/style.md` and
`cpp/portability.md` (brace-expansion glob) and `platformio/style.md` (`src/**`)
load too. A line-based lint of every `paths:` block found no problems.

### 2026-12-05 22:37 MST — Phase 3: BES example

**Prompt:**

> complete all phases

Moved `conventions/bes/` to `examples/bes/` and removed `conventions/`. Replaced
the forked `CLAUDE.md` with `examples/bes/project.md` (description, architecture,
code layout, feature proposals TBD, platform choices for `cpp` and `autotools`, and
repo quirks: BES/libdap error classes, raw-pointer ownership in libdap APIs, root
`.clang-format`, and the "Goals, not yet enforced" list, which now also overrides
the platform rules that ask for `-Wextra`/`clang-tidy`/Doxygen). Reduced
`rules/build-autotools.md` → `rules/build.md` and `rules/testing.md` to what
isn't already in `platforms/autotools/`. Every line of the old `CLAUDE.md` after
the shared block maps to `project.md`, the BES rules, or `platforms/cpp` /
`platforms/autotools`; nothing was dropped. "Oldest Autoconf / Automake" is TBD (the
old file never said). Added `examples/README`.

### 2026-12-05 22:38 MST — Phase 4: install script

`scripts/link-swe-claude.sh` rewritten for the layered layout: `CLAUDE.md` links
to `template/CLAUDE.md` (a link to any other swe-claude file is re-pointed);
`.claude` is a real directory with `commands/` and `agents/` linked, and
`settings.json`, `rules/project.md` (from `template/project.md` or the `-e`
example), `rules/project/` (`-e`), and `rules/<platform>/` (`-p`, repeatable)
copied only when absent; `ai-docs`/`ai-plans` copied as before. `-c` removed.
Platform/example names are validated before anything changes. An older-layout
`.claude` link into swe-claude is replaced; a dry run of that migration reports
the plan without looking through the old link. Git excludes unchanged in effect:
`/CLAUDE.md`, `/CLAUDE.md.orig`, `/.claude`, `/ai-docs`, `/ai-plans`.

Tested in `/tmp/swe-claude-p4`: dry run, real install with `-p cpp -p autotools
-e bes`, idempotent re-run, migration from the jhrg/re-org layout (`.claude` →
`template/.claude`, `CLAUDE.md` → `conventions/bes/CLAUDE.md`), a non-git target
with `-p python`, a target whose `.claude` links elsewhere (left alone, exit 1),
and bad arguments (unknown platform/example, `../x`, the removed `-c`, a target
inside swe-claude). All behaved as intended.

### 2026-12-05 22:39 MST — Phase 5: /init-planning and docs

- `/init-planning` now fills `.claude/rules/project.md` (placeholders, a "Platform
  choices" subsection per installed platform from its "Choices this platform needs",
  code layout, repo quirks, feature proposals) and says not to edit `CLAUDE.md` or
  platform rule files; missing platforms are installed with `-p`, not written.
- `README.md`: tree shows `template/project.md`, `platforms/`, `examples/`; new
  "How a project's instructions are layered" table; install options rewritten for
  `-p`/`-e`; first steps point at `project.md`.
- Root `CLAUDE.md`: layout table, layer-placement rules (no placeholders in
  platforms, valid `paths:` frontmatter), keep-in-step list, testing notes
  (`/context`, and that a session scratchpad won't load rules).
- `platforms/README` install note updated. `template/project.md`'s last placeholder
  renamed `{{REPO QUIRKS ...}}` so no `CONVENTIONS` remains outside history.

Completeness checks: `grep -c '{{' template/CLAUDE.md` → 0; `grep -rn '{{' platforms/`
→ 0 outside the README; `CONVENTIONS` / `conventions/` / `-c` references → only in
TASK-001/TASK-002 history.

### 2026-12-05 22:41 MST — Verification (all phases implemented)

Installed three fresh targets under `/tmp/swe-claude-v` with the new script and ran
Claude Code 2.1.335 (haiku, headless) in each:

| Target | At startup | After reading a test file |
|---|---|---|
| `-p cpp -p cmake` | `CLAUDE.md`, `project.md`, cpp + cmake `platform.md` | + `cmake/testing.md`, `cpp/style.md`, `cpp/portability.md` |
| `-p cpp -p autotools -e bes` | `CLAUDE.md`, BES `project.md`, cpp + autotools `platform.md` | + `autotools/testing.md`, BES `project/testing.md`, cpp style + portability |
| `-p python` | `CLAUDE.md`, `project.md`, python `platform.md` | + `python/testing.md`, `python/style.md` |

All 10 commands and `requirements-reviewer` were available. A read-only
`/init-planning` in the Python target interviewed for `project.md`, listed exactly
the ten choices from `python/platform.md`, and stopped for the dirty tree and branch
name as the process rules require. The BES layering was checked by mapping every
line of the old `conventions/bes/CLAUDE.md` (Phase 3) rather than by a diff.

Plan status → In Review; TASK-002 → In Progress. **Done is for the user to set.**
Noticed, not changed: `template/CLAUDE.md` still hard-codes `jhrg/<slug>` branch
names, so `/init-planning` in an unrelated project suggested `jhrg/init-planning`.

### 2026-12-06 10:28 MST — Branch naming moved to the project layer

User approved moving the hard-coded `jhrg/<slug>` rule out of the process layer
(seen in verification: `/init-planning` in an unrelated repo proposed
`jhrg/init-planning`). `template/CLAUDE.md` now defers to a new "Branch names"
field in `.claude/rules/project.md`, and asks the user (offering to record it) when
that field is missing or TBD. `template/project.md` gained the field;
`examples/bes/project.md` records `jhrg/<slug>`; `/init-planning` asks for it as its
own question (branching dropped from the "Repo quirks" prompt). No `jhrg` remains in
`template/` or `platforms/`. Not re-run live; status unchanged (In Review).

### 2026-12-06 10:37 MST — Marked Done

User: "Mark TASK-002 Done". Plan status In Review → Done; TASK-002 in TASK-LOG
In Progress → Done.
