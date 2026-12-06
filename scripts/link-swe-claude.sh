#!/usr/bin/env bash
# link-swe-claude.sh - install swe-claude's template into another project.
#
# Usage: link-swe-claude.sh [-n] [-p PLATFORM]... [-e EXAMPLE] TARGET_DIR
#   -n            dry run: report what would happen, change nothing
#   -p PLATFORM   install platforms/PLATFORM as .claude/rules/PLATFORM (repeatable),
#                 e.g. -p cpp -p autotools
#   -e EXAMPLE    start the project layer from examples/EXAMPLE: its project.md
#                 becomes .claude/rules/project.md and its rules/ go to
#                 .claude/rules/project/, e.g. -e bes
#
# What goes where in TARGET_DIR:
#   CLAUDE.md               symlink to template/CLAUDE.md (shared process rules).
#                           An existing CLAUDE.md is moved to CLAUDE.md.orig; a link
#                           to another swe-claude file is re-pointed.
#   .claude/                a real directory, holding:
#     commands, agents      symlinks into template/.claude, so they stay current
#     settings.json         copied from the template if absent
#     rules/project.md      copied from template/project.md (or the -e example) if
#                           absent; never overwritten
#     rules/project/        the -e example's path-scoped rules; existing files kept
#     rules/PLATFORM/       copied from platforms/ (-p) if absent; never overwritten
#   ai-docs, ai-plans       copied from the template if absent; they belong to the
#                           project from then on
# Rule files are copied, not linked: Claude Code ignores `paths:` scoping on rule
# files that link outside the project.
# A .claude that is a symlink into swe-claude (the older layout) is replaced by
# the real-directory layout. Any other existing file is reported and left alone.
# If TARGET_DIR is in a git work tree, the installed names are added to that repo's
# .git/info/exclude so they never show up in 'git status'.
# Safe to re-run. Exit status is 1 if anything could not be installed.
#
# Written for bash 3.2 (macOS) and later.

set -u

prog=$(basename "$0")
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
TPL=$ROOT/template

usage() { echo "usage: $prog [-n] [-p PLATFORM]... [-e EXAMPLE] TARGET_DIR" >&2; exit 2; }
say()   { printf '%s\n' "$*"; }
warn()  { printf '%s: %s\n' "$prog" "$*" >&2; }
run()   { if [ "$dry_run" -eq 1 ]; then say "  (dry run) $*"; else "$@"; fi; }

# exists PATH: true for files, dirs, and symlinks (including broken ones)
exists() { [ -e "$1" ] || [ -L "$1" ]; }

# links_to PATH SRC: true if PATH is a symlink to SRC
links_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }

# is_swe_link PATH: true if PATH is a symlink to anything in swe-claude
is_swe_link() { [ -L "$1" ] && case $(readlink "$1") in "$ROOT"/*) true ;; *) false ;; esac; }

# names DIR: the subdirectory names of DIR, space-separated
names() { (cd "$1" && set -- */ && echo "${@%/}"); }

dry_run=0
platforms=""
example=""
while getopts np:e: opt; do
    case $opt in
        n) dry_run=1 ;;
        p) platforms="$platforms $OPTARG" ;;
        e) example=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] || usage

for p in $platforms; do
    case $p in */*|.*) warn "not a platform name: $p"; exit 1 ;; esac
    [ -f "$ROOT/platforms/$p/platform.md" ] ||
        { warn "no such platform: $p (have: $(names "$ROOT/platforms"))"; exit 1; }
done
if [ -n "$example" ]; then
    case $example in */*|.*) warn "not an example name: $example"; exit 1 ;; esac
    [ -f "$ROOT/examples/$example/project.md" ] ||
        { warn "no such example: $example (have: $(names "$ROOT/examples"))"; exit 1; }
fi

TARGET=$(cd "$1" 2>/dev/null && pwd -P) || { warn "not a directory: $1"; exit 1; }
case $TARGET in
    "$ROOT"|"$ROOT"/*) warn "target is inside swe-claude itself"; exit 1 ;;
esac

say "Installing $TPL into $TARGET"

excludes=""        # space-separated names to add to .git/info/exclude
status=0

# make_link SRC DEST: link SRC as $TARGET/DEST
make_link() {
    local src=$1 dest=$2 path="$TARGET/$2"
    if links_to "$path" "$src"; then
        say "ok:   $dest already links to $src"
    elif exists "$path"; then
        warn "$dest already exists in $TARGET; not linking $src"
        status=1
        return 1
    else
        say "link: $dest -> $src"
        run ln -s "$src" "$path" || { status=1; return 1; }
    fi
}

# copy_new SRC DEST: copy SRC (file or dir) to $TARGET/DEST unless DEST exists
copy_new() {
    local src=$1 dest=$2
    if exists "$TARGET/$dest"; then
        say "ok:   $dest already exists; leaving it alone"
    else
        say "copy: $src -> $dest"
        run cp -R "$src" "$TARGET/$dest" || status=1
    fi
}

# make_dir DEST: create $TARGET/DEST if needed
make_dir() {
    [ -d "$TARGET/$1" ] && [ ! -L "$TARGET/$1" ] && return 0
    say "mkdir: $1"
    run mkdir -p "$TARGET/$1" || { status=1; return 1; }
}

in_git=0
git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1

is_tracked() {
    [ "$in_git" -eq 1 ] && git -C "$TARGET" ls-files --error-unmatch -- "$1" >/dev/null 2>&1
}

# --- CLAUDE.md: link to the shared process file.
c="$TARGET/CLAUDE.md"
if is_swe_link "$c" && ! links_to "$c" "$TPL/CLAUDE.md"; then
    say "relink: CLAUDE.md was -> $(readlink "$c")"
    if run rm "$c"; then
        if [ "$dry_run" -eq 1 ]; then say "link: CLAUDE.md -> $TPL/CLAUDE.md"
        else make_link "$TPL/CLAUDE.md" CLAUDE.md; fi
    else
        status=1
    fi
elif exists "$c" && ! links_to "$c" "$TPL/CLAUDE.md"; then
    if exists "$c.orig"; then
        warn "CLAUDE.md and CLAUDE.md.orig both exist in $TARGET; leaving both alone (CLAUDE.md NOT linked)"
        status=1
    else
        if is_tracked CLAUDE.md; then
            warn "CLAUDE.md is tracked by git in $TARGET; git will now report it as changed"
            warn "  to hide that locally: git -C '$TARGET' update-index --skip-worktree CLAUDE.md"
        fi
        say "move: CLAUDE.md -> CLAUDE.md.orig"
        if run mv "$c" "$c.orig"; then
            excludes="$excludes CLAUDE.md.orig"
            if [ "$dry_run" -eq 1 ]; then say "link: CLAUDE.md -> $TPL/CLAUDE.md"
            else make_link "$TPL/CLAUDE.md" CLAUDE.md; fi
        else
            status=1
        fi
    fi
else
    make_link "$TPL/CLAUDE.md" CLAUDE.md
fi
excludes="$excludes CLAUDE.md"

# --- .claude: a real directory. Replace an older-layout link into swe-claude.
claude_ok=1
if is_swe_link "$TARGET/.claude"; then
    say "remove: .claude (older layout, linked to $(readlink "$TARGET/.claude"))"
    if [ "$dry_run" -eq 1 ]; then              # the old link is still there, so don't look inside it
        say "  (dry run) then install .claude as on a fresh target:"
        say "  (dry run) commands, agents links; settings.json; rules/project.md${example:+ and rules/project/ from $example}${platforms:+; rules/:$platforms}"
        claude_ok=0
    else
        rm "$TARGET/.claude" || { status=1; claude_ok=0; }
    fi
elif [ -L "$TARGET/.claude" ]; then
    warn ".claude in $TARGET is a link to $(readlink "$TARGET/.claude"); leaving it alone (nothing installed in .claude)"
    status=1
    claude_ok=0
elif exists "$TARGET/.claude" && [ ! -d "$TARGET/.claude" ]; then
    warn ".claude in $TARGET is not a directory; leaving it alone (nothing installed in .claude)"
    status=1
    claude_ok=0
fi

if [ "$claude_ok" -eq 1 ]; then
    make_dir .claude
    make_link "$TPL/.claude/commands" .claude/commands
    make_link "$TPL/.claude/agents" .claude/agents
    copy_new "$TPL/.claude/settings.json" .claude/settings.json
    make_dir .claude/rules

    if [ -n "$example" ]; then
        ex="$ROOT/examples/$example"
        if exists "$TARGET/.claude/rules/project.md"; then
            say "ok:   .claude/rules/project.md already exists; not replacing it with $example's"
        else
            copy_new "$ex/project.md" .claude/rules/project.md
        fi
        if [ -d "$ex/rules" ]; then
            make_dir .claude/rules/project
            for f in "$ex"/rules/*.md; do
                [ -e "$f" ] || continue
                copy_new "$f" ".claude/rules/project/$(basename "$f")"
            done
        fi
    else
        copy_new "$TPL/project.md" .claude/rules/project.md
    fi

    for p in $platforms; do
        copy_new "$ROOT/platforms/$p" ".claude/rules/$p"
    done
fi
excludes="$excludes .claude"

# --- ai-docs, ai-plans: copied once; afterwards they belong to the project.
for name in ai-docs ai-plans; do
    if is_swe_link "$TARGET/$name"; then
        warn "$name links to $(readlink "$TARGET/$name") (older layout); its contents are shared with"
        warn "  swe-claude. Replace the link with a copy of what it holds, then re-run."
        status=1
    else
        copy_new "$TPL/$name" "$name"
    fi
    excludes="$excludes $name"
done

# --- Keep the installed names out of the project's git status.
if [ "$in_git" -eq 1 ]; then
    ex=$(git -C "$TARGET" rev-parse --git-path info/exclude)
    case $ex in /*) ;; *) ex="$TARGET/$ex" ;; esac
    prefix=$(git -C "$TARGET" rev-parse --show-prefix)
    for name in $excludes; do
        exists "$TARGET/$name" || [ "$dry_run" -eq 1 ] || continue
        is_tracked "$name" && continue          # excluding a tracked path does nothing
        pat="/$prefix$name"
        grep -qxF "$pat" "$ex" 2>/dev/null && continue
        say "git:  add $pat to $ex"
        if [ "$dry_run" -eq 0 ]; then
            mkdir -p "$(dirname "$ex")" && printf '%s\n' "$pat" >> "$ex"
        fi
    done
fi

exit $status
