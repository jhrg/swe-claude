<!-- Installed as .claude/rules/project.md. It has no `paths:` frontmatter, so
     Claude loads it every session, like CLAUDE.md. This is the one file that
     describes THIS repo: fill it in (or let /init-planning do it) and keep it short.
     Leave anything not yet decided as TBD rather than guessing. Delete these
     comments once it's filled in.
     Rules that only matter for some files (e.g. how tests under tests/ are laid
     out) go in .claude/rules/project/*.md with `paths:` frontmatter instead. -->

# Project: {{PROJECT_NAME}}

**What this project is:** {{ONE_LINE_DESCRIPTION}}

**Where the code lives:** {{top-level layout — e.g. `src/` library, `apps/` tools,
`modules/` plugins — and anything that looks like code but isn't ours (vendored,
generated)}}

**Issue tracker:** {{where bug reports and proposed features are collected — one
of: `none`; `github OWNER/REPO, mirror: BUG, FEAT, TASK` (the mirror list names which
new entries the commands offer to copy out as GitHub issues: any of `BUG`, `FEAT`,
`TASK`, or `none` for import only); or another tracker's name and what a link to it looks
like (recorded as a FEAT's `Origin:` only, with no integration)}}

**Branch names:** {{the pattern for new work branches, with an example — e.g.
`<initials>/<slug>` (`ab/sd-debug-log`) or `feature/<slug>`; `<slug>` is a short
kebab-case description of the item}}

## Platform choices

<!-- One subsection per platform installed under .claude/rules/<platform>/. Each
     platform's platform.md lists the choices it needs ("Choices this platform
     needs"); record this repo's answer to each here. Example:

### cpp
- Compilers & platforms: GCC 9+ and Clang 12+ on Linux; Apple Clang on macOS
- Unit-test framework: CppUnit
-->

{{one subsection per installed platform, answering its "Choices this platform needs"}}

## Repo quirks

<!-- What a fresh Claude session would get wrong here even knowing the platform
     conventions. Examples: more than one build system (and which is canonical),
     tests that need a running service or downloaded data, generated files that must
     not be edited, a test layout that differs from the platform's default, commands
     that only work from a particular directory. -->

{{REPO QUIRKS — build and test commands, which branch PRs target, and anything a fresh
Claude session needs to stop guessing}}
