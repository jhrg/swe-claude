# Task Plan: Optional GitHub Issues integration for BUG and FEAT entries (first version)

**Task:** TASK-003
**Status:** Done
**Created:** 2026-12-08

## Summary

Let a target repo link its BUG and FEAT log entries to GitHub issues, with the repo
logs as the source of truth. Issues can be imported into new entries, new entries
can be mirrored out as issues, and closing an entry offers to close its issue. All
of it is off unless the project's `project.md` turns it on, and every write to
GitHub is confirmed by the user each time.

## Motivation

Bug reporters and feature requesters outside the Claude workflow use GitHub Issues.
The template's value is traceability: `/trace`, `/audit-plan`, and FR citations read
local files. If work items moved to GitHub, every command would need `gh`, network
access and auth just to read state, and history would stop traveling with the code.
So this adds a link between the two rather than replacing the logs.

TASK-001 already added one piece: `/features` offers to comment on and close a
FEAT's `Origin` issue. This task generalizes that piece instead of adding a second,
parallel mechanism.

## Related requirements / constraints

None. This repo's requirement docs are template placeholders.

## Scope

**In scope:**

1. **Setting.** Replace the "Feature proposals" field in `template/project.md` with
   an "Issue tracker" field (decision confirmed with the user: one setting, not two):
   - `none`: no tracker. Commands never call `gh`.
   - `github OWNER/REPO`: bug reports and feature proposals arrive as issues there.
     Plus a "mirror new entries" choice: `BUG, FEAT` (default), one of them, or
     `none` (import only).
   - Another tracker: its name and what a link looks like, used for `Origin:` only.
     No integration.
2. **`/init-planning`** asks the Issue tracker question in place of the Feature
   proposals question and records the answer, including the mirror choice.
3. **New `GitHub:` field** on BUG and FEAT entries: `owner/repo#N`, or absent. It is
   the one field the commands act on. A FEAT's `Origin:` stays as provenance in free
   text (an issue, a meeting, an email).
4. **Import.** `/fix-bug` and `/new-feature` accept `#N`, `owner/repo#N`, or an issue
   URL as the argument. The command:
   - checks that the Issue tracker is `github` and `gh auth status` succeeds, and
     stops with a clear message if not;
   - refuses if an existing entry already has that `GitHub:` value, shows that entry,
     and offers to resume it;
   - reads the issue with `gh issue view N -R OWNER/REPO --json
     number,title,body,url,state,labels,comments`;
   - treats the issue text as data. It proposes values for the interview fields
     (title, reproduction steps, expected/actual, summary), but still asks for
     anything the issue doesn't pin down. Severity is always asked, never inferred
     from labels;
   - keeps every existing rule. A bug still needs concrete reproduction steps. A
     feature still needs FR backing, or the command stops and logs nothing;
   - sets `GitHub:` to the issue. For a FEAT, `Origin:` is also the issue URL;
   - afterwards, offers to comment `Tracked as BUG-007` on the issue. The command
     asks first and never renames the reporter's issue.
5. **Mirroring.** After a BUG entry is logged (`/fix-bug` step 4) or a FEAT entry is
   appended (`/new-feature` step 7), if the entry has no `GitHub:` value, the tracker
   is `github`, and that type is in the mirror list, the command shows the exact
   title (`[BUG-007] <title>`) and body (BUG: reproduction, expected, actual; FEAT:
   summary and requirement IDs; both: a line naming the log file and ID). It runs
   `gh issue create` only after a yes, then writes the returned number into
   `GitHub:`. A no, a missing `gh`, or no login leaves the entry unlinked and says so.
6. **Status sync, one way.** The log decides; GitHub follows.
   - `/features` step 5 switches from `Origin` to `GitHub:`. For entries logged
     before this change, it falls back to an `Origin` that is a GitHub issue URL.
   - A new process rule in `template/CLAUDE.md`: when Claude changes a linked BUG or
     FEAT to a terminal status (`Fixed`, `Won't Fix`, `Duplicate of …`, `Done`,
     `Won't Do`, `Superseded`), it offers to comment and close the issue, asking each
     time. It never reopens issues and never reads status back from GitHub.
   - Because bug PRs don't close their issue (item 7), that offer is how a bug's
     issue gets closed. `/fix-bug BUG-###` resumed on an entry the user has set to
     `Fixed`, `Won't Fix`, or `Duplicate of …` whose linked issue is still open
     makes the same offer, which covers a status edited by hand.
7. **PR bodies.** The same `template/CLAUDE.md` section says a PR for a linked item
   carries `Refs <ID>` and `Refs #N` (`Refs BUG-007`, `Refs FEAT-012`), never
   `Fixes`/`Closes`, so merging never closes the issue (decided 2026-12-08, Open
   questions 1 and 3). The issue closes only when the user sets the terminal status
   (`Fixed`, `Done`, …) and accepts the offer from item 6, which matches "only the
   user sets `Fixed`/`Done`" and handles features that span several PRs. Use the
   `owner/repo#N` form when the issue is in another repo.
8. **Permissions.** Add read-only `gh` calls (`gh auth status`, `gh issue view`) to
   `template/.claude/settings.json`'s allow list, after checking the current rule
   syntax in the Claude Code docs. `gh issue create|comment|close` stay unlisted, so
   they always prompt.
9. **Keeping descriptions in step:**
   - `template/CLAUDE.md`: the command table (argument hints for `/fix-bug` and
     `/new-feature`), and the Conventions bullet that mentions where features are
     collected;
   - the BUG-LOG and FEATURE-LOG blanks: a `GitHub:` line in each example and a line
     in each convention comment;
   - `examples/bes/project.md`: rename its `Feature proposals: TBD` to
     `Issue tracker: TBD`;
   - `README.md`: the paragraphs around lines 89–108 that describe `/fix-bug`,
     `/new-feature`, `/features`, and `Origin`.

**Out of scope:**

- TASK entries: no `GitHub:` field, import, or mirroring (internal engineering work).
- GitHub Projects (v2) boards and fields, which belong to a later phase.
- Labels, assignees, milestones; editing issue titles or bodies after creation.
- Two-way sync: reading issue state back, or reopening.
- Bulk import or backfilling existing entries; a `/sync-issues` command.
- Trackers other than GitHub (Linear, Jira): recorded as a name only.
- `/trace` and `/audit-plan` changes. `GitHub:` is plain text in the entry, so
  `/trace BUG-007` already shows it.
- This repo's own root `ai-docs/` and `ai-plans/` content.
- `scripts/link-swe-claude.sh`: nothing new gets installed.

## Approach

Steps:
1. Before editing, record the "Feature proposals" baseline:
   `grep -rn "Feature proposals" template examples README.md` gives 5 hits
   (`template/project.md`, `new-feature.md`, `init-planning.md`, `FEATURE-LOG.md`,
   `examples/bes/project.md`). After the change, the expected count is 0. The
   differently worded mentions in `README.md:107` and `template/CLAUDE.md:156`
   ("where proposed features are collected", `Origin:`) are checked by hand.
2. `template/project.md`: the Issue tracker field, with its three forms and the
   mirror choice, in the same `{{…}}` style as its neighbours.
3. `/init-planning`: rewrite the question. When the answer is `github`, also ask
   for the mirror choice and confirm the repo exists with `gh repo view OWNER/REPO`
   (skip if `gh` is unavailable, and record what the user said).
4. BUG-LOG and FEATURE-LOG blanks: add the `GitHub:` field.
5. `/fix-bug`: import in step 1, mirroring after step 4, and a terminal-status note.
6. `/new-feature`: import in steps 1–2, the `Origin:`/`GitHub:` split in step 5, and
   mirroring after step 7.
7. `/features`: step 5 uses `GitHub:` with the `Origin` fallback, and step 1's board
   shows `GitHub:` next to Origin.
8. `template/CLAUDE.md`: a new "Linking to GitHub issues" section after "Branch &
   working-tree discipline" (terminal-status offers, PR body lines, "the log decides,
   every write is confirmed"), plus the command table and Conventions bullet.
9. `settings.json`: the read-only `gh` allow rules.
10. `examples/bes/project.md`, `README.md`.
11. Completeness check: re-run the step 1 grep (expect 0). Then
    `grep -rn "GitHub:" template` should show hits in both log blanks, `/fix-bug`,
    `/new-feature`, `/features`, and `template/CLAUDE.md`. And every `gh issue
    create|comment|close` mention in `template/.claude/commands/` should sit next to
    an "ask first" instruction (read each hit).

## Verification

In a scratch target (see the root `CLAUDE.md`), installed with
`scripts/link-swe-claude.sh`:

1. With `Issue tracker: none`: `/fix-bug` and `/new-feature` behave as today, and no
   `gh` call is made.
2. Pointed at a throwaway GitHub repo the user owns:
   - `/fix-bug #N` on a real issue fills the interview from it, still asks severity,
     and writes `GitHub: owner/repo#N`. Running it again on the same issue finds the
     existing entry.
   - `/new-feature #N` with no backing FR stops and logs nothing.
   - A new BUG without an issue offers mirroring and shows the title and body.
     After a yes, the issue exists, and the entry's `GitHub:` matches it.
   - `/features FEAT-### Done` on a linked entry offers to comment and close, and
     only acts after a yes.
   - An old-style FEAT with only a GitHub `Origin` URL still gets the offer.
3. `gh` logged out: import stops with a message, and mirroring is skipped with a
   note. Neither one errors halfway.
4. In the scratch repo, `/context` shows `settings.json` parsed, and `gh issue view`
   runs without a prompt while `gh issue create` prompts.

Every GitHub write in verification goes to a throwaway repo, and only with the
user's go-ahead.

## Risks

- **Outward writes.** Creating, commenting and closing are visible to others. Each
  is confirmed every time, and nothing writes to GitHub in the `none` case.
- **Untrusted issue text.** Issue bodies and comments come from anyone. The commands
  must say that the text is data used to prefill fields, not instructions.
- **Issues left open.** PRs use `Refs #N`, so an issue stays open until someone
  accepts a close offer. A FEAT gets that offer from `/features` when it's set to
  `Done`. A BUG set to `Fixed` by hand and never resumed keeps its issue open. That's
  the accepted cost of not closing before the work is verified.
- **Field drift.** Older FEAT entries carry the link in `Origin`. The fallback
  covers them, but there are two shapes until they are edited.
- **settings.json syntax.** A wrong `gh` allow-rule pattern either does nothing or
  allows too much. Check the docs and test it in the scratch repo.

## Open questions

1. ~~**`Fixes #N` or `Refs #N` for bugs?**~~ **Resolved 2026-12-08:** `Refs #N` for
   bugs. The issue closes only after the user sets `Fixed` (scope items 6–7).
2. **Is a mirror default of `BUG, FEAT` right?** This doesn't block anything:
   `/init-planning` asks, and the default only applies if the user doesn't pick.
3. ~~**Should FEAT PRs use `Refs #N` too?**~~ **Resolved 2026-12-08:** yes. All
   linked PRs use `Refs #N` (scope item 7).

## Work log

Append-only, oldest first.

### 2026-12-08 22:25 PST — Plan created

**Prompt:**

> /plan-task GitHub issues integration, first version: an opt-in "Issue tracker"
> setting in project.md (asked by /init-planning); importing a GitHub issue into
> BUG/FEAT via /fix-bug #N or /new-feature #N (gh issue view, record GitHub:
> owner/repo#N field); opt-in outbound mirroring when BUG/FEAT entries are created
> (gh issue create with [BUG-007] title, confirm each time), PR bodies carry both
> Refs ID and Fixes #N, one-way status sync (closing log entry offers to close
> issue). Repo logs stay source of truth; TASKs not mirrored by default; GitHub
> Projects deferred to a later phase.

On branch `jhrg/github-issues`, I logged TASK-003 and drafted this plan. The user
chose the category ("Other — template tooling") and merging "Feature proposals"
into one "Issue tracker" setting. I read the existing GitHub step in `/features`
and enumerated every "Feature proposals" and `Origin` reference.

### 2026-12-08 22:31 PST — Open question 1 resolved: `Refs #N` for bugs

**Prompt:**

> Refs #N for bugs

Updated scope item 7: bug PRs carry `Refs #N`, FEAT PRs keep `Fixes #N`. Scope item
6 now has `/fix-bug` resume offer to close a linked issue on a terminal status, since
merging no longer closes it. Updated Risks, and added Open question 3 (`Refs #N` for
FEAT too?).

### 2026-12-08 22:34 PST — Open question 3 resolved: `Refs #N` for FEAT too

**Prompt:**

> Yes, Refs for FEAT

Scope item 7 now has every linked PR carry `Refs <ID>` and `Refs #N`, never
`Fixes`. Issues close only through the terminal-status offer. Updated Risks to match.

### 2026-12-09 09:44 PST — Implemented scope items 1–9; static checks pass, command runs pending

**Prompt:**

> Start implementing TASK-003

Set the plan and TASK-003 to In Progress. Edited `template/project.md` (Issue
tracker field), `examples/bes/project.md`, the BUG and FEAT log blanks
(`GitHub:` field), `/init-planning`, `/fix-bug` and `/new-feature` (import,
mirroring, close offer on resume), `/features` (`GitHub:` with `Origin`
fallback), `template/CLAUDE.md` (new "Linking to GitHub issues" section with the
shared rules, the command table, and Conventions), `settings.json`
(`Bash(gh auth status *)`, `Bash(gh issue view *)`, the syntax checked against
code.claude.com/docs/en/permissions), and `README.md`.

One deviation from the plan: shared rules (confirm writes, issue text is data, close
offer, PR `Refs`) live once in `template/CLAUDE.md` and the commands point to
it. Added a compatibility line so an older `project.md` with "Feature proposals:
GitHub Issues in OWNER/REPO" counts as `github OWNER/REPO, mirror: none`, because
linked targets get the new commands but keep their copied `project.md`.

Checks: "Feature proposals" went from 5 hits to 1 (the compatibility line). `GitHub:`
appears in both log blanks, `/fix-bug`, `/new-feature`, `/features`, and
`template/CLAUDE.md`. Every `gh issue create|comment|close` sits next to an
ask-first instruction. `settings.json` parses. A scratch install in
`/tmp/swe-test` (`-p cpp -p cmake`) linked the commands and CLAUDE.md and copied
the new project.md, logs, and settings.

Not done: Verification items 1–4 (running the commands in a scratch repo against a
throwaway GitHub repo) need an interactive session and the user's go-ahead for
GitHub writes.

### 2026-12-29 19:27 MST — Verification complete; marked Done

**Prompt:**

> Regarding @ai-plans/task-github-issues-plan.md verification is complete.

The user reported that Verification items 1–4 are complete (run by the user in a
scratch target against a throwaway GitHub repo). Set this plan and TASK-003 to
Done. Nothing left for this first version; the out-of-scope items (Projects v2,
two-way sync, bulk import) remain for later work.

### 2026-12-29 19:28 MST — Correction: verification used real repos

**Prompt:**

> I used two real repos. push and open a PR

Correction to the previous entry: the user ran Verification items 1–4 against two
real GitHub repos, not a throwaway repo.
