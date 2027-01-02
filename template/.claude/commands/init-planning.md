---
description: First-time setup — interview the user and seed the requirement docs for this project
---

Set up this project's requirement docs for the first time. This is for a project that
either has no real content in `ai-docs/requirements/` yet, or is having this template
folded into an existing codebase.

## Steps

1. **Look around first.** If there's existing code, read the top-level structure and
   any existing README/docs to form a rough picture — but treat it as *context for
   your questions*, not as a source of requirements to transcribe. Code shows what was
   built; it doesn't reliably say what was intended or why, and "the code does X" is
   not the same claim as "FR-001: the system must do X."

2. **Interview before writing anything**, in one message where possible, using
   structured questions where the answer is a choice:
   - What is this project, in a sentence or two, and what's it called? (→
     `{{PROJECT_NAME}}` and `{{ONE_LINE_DESCRIPTION}}` in `.claude/rules/project.md`)
   - What are the 3-8 most important things it must do right now? (→ seed `FR-###`
     entries — don't try to exhaustively capture everything in one pass)
   - Any hard non-functional targets already known — performance, security,
     compliance? (→ seed `NFR-###` entries; skip if genuinely not decided yet)
   - Any hard constraints — things that must never be done, or technology/regulatory
     boundaries already fixed? (→ seed `IC-###` entries)
   - Which platforms does it use? List the folders under `.claude/rules/` that have a
     `platform.md` (e.g. `cpp/`, `autotools/`) and confirm they're the right ones. If
     one is missing, tell the user to install it with swe-claude's
     `scripts/link-swe-claude.sh -p <platform>` (or to copy the folder from
     swe-claude's `platforms/`) — don't write platform rules yourself.
   - For each installed platform, the items in its `platform.md` under "Choices this
     platform needs" (→ a subsection per platform under "Platform choices" in
     `.claude/rules/project.md`).
   - Where the code lives, and the repo's quirks: build and test commands, more than
     one build system, tests that need services or data, generated files —
     whatever a fresh Claude session would otherwise have to rediscover.
     (→ "Where the code lives" and "Repo quirks" in `.claude/rules/project.md`)
   - How are new work branches named — a pattern and one real example, e.g.
     `<initials>/<slug>` or `feature/<slug>`? (→ "Branch names" in
     `.claude/rules/project.md`; the process rules in `CLAUDE.md` use it for every
     new plan, bug, task, or feature branch.)
   - Where does the project collect bug reports and proposed features: GitHub
     Issues (which `OWNER/REPO`?), another tracker (which one, and what does a link
     look like?), or nowhere in particular? (→ "Issue tracker" in
     `.claude/rules/project.md`, so `/new-feature` knows what an `Origin:` value
     looks like. If the answer is "nowhere", record `none`; `Origin:` will usually
     be `TBD`.)
     - **If GitHub:** ask which new entries `/fix-bug`, `/new-feature`, and
       `/plan-task` should *offer* to copy out as GitHub issues: `BUG, FEAT, TASK`
       (default), any subset, or `none` (import issues only, never create them). Each copy is still confirmed
       when it happens. If `gh auth status` succeeds, check the repo exists with
       `gh repo view OWNER/REPO`. If `gh` is missing or not logged in, record what
       the user said and note in the report that `gh` needs setting up. Record it as
       `github OWNER/REPO, mirror: BUG, FEAT, TASK`.
     - **Another tracker:** record its name and link shape. The commands only use
       it for `Origin:` and never call it.

   **Do not guess these from the code.** A codebase can suggest candidates worth
   asking about, but the requirement doc should reflect what the user confirms, not
   what looks plausible. Leave a field `TBD` rather than filling it with an inference.

3. **Fill in `.claude/rules/project.md`**: every `{{...}}` placeholder and the
   "Platform choices" subsections, then delete its instructional HTML comments.
   Don't edit `CLAUDE.md` — it's the shared process file, the same in every repo
   (and often a symlink into swe-claude) — and don't edit the platform rule files; a
   project-specific exception to a platform rule goes in `project.md`, which wins
   when they disagree.

4. **Seed the requirement docs** with what the interview produced, following the
   existing table/section formats. Delete the `_EXAMPLE_` rows/sections in each file
   as you go — leave them only in files where nothing real was added yet, so the
   shape is still visible.

5. **Do not write `ai-plans/`, `ai-docs/decisions/DECISIONS.md`, or
   `ai-docs/features/FEATURE-LOG.md` content** — those fill in as work actually
   happens, not from a first interview.

6. **Report back** what was written and, just as importantly, what's still `TBD` or
   unasked — so the user can see the gaps rather than discover them later.
