#!/usr/bin/env bash
# link-swe-claude.sh - install swe-claude's template into another project.
#
# Usage: link-swe-claude.sh [-n] [-c FILE] TARGET_DIR
#   -n        dry run: report what would happen, change nothing
#   -c FILE   the CLAUDE file to link as TARGET_DIR/CLAUDE.md, given relative to the
#             swe-claude repo root (default template/CLAUDE.md),
#             e.g. -c conventions/bes/CLAUDE.md
#
# Installs from swe-claude's template/ directory into TARGET_DIR:
#   .claude            symlinked, so the commands and agents stay current with
#                      swe-claude. If TARGET_DIR already has its own .claude, report
#                      it and leave it alone. A link from an older layout (to
#                      swe-claude/.claude) is re-pointed.
#   CLAUDE.md          symlinked. An existing CLAUDE.md is moved to CLAUDE.md.orig
#                      first; one that already links to another CLAUDE file in
#                      swe-claude is re-pointed.
#   ai-docs, ai-plans  COPIED, not linked: they hold the project's own requirements
#                      and plans, which must not be written into the template. If
#                      TARGET_DIR already has one, it is left alone (a link to
#                      swe-claude from an older layout is reported, not changed).
# If TARGET_DIR is in a git work tree, the new names are added to that repo's
# .git/info/exclude so they never show up in 'git status'.
# Safe to re-run: anything already installed is left as it is.
# Exit status is 1 if anything could not be installed (e.g. the project has its own .claude).
#
# Written for bash 3.2 (macOS) and later.

set -u

prog=$(basename "$0")
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
TPL=$ROOT/template

usage() { echo "usage: $prog [-n] [-c FILE] TARGET_DIR" >&2; exit 2; }
say()   { printf '%s\n' "$*"; }
warn()  { printf '%s: %s\n' "$prog" "$*" >&2; }
run()   { if [ "$dry_run" -eq 1 ]; then say "  (dry run) $*"; else "$@"; fi; }

# exists PATH: true for files, dirs, and symlinks (including broken ones)
exists() { [ -e "$1" ] || [ -L "$1" ]; }

# links_to PATH SRC: true if PATH is a symlink to SRC
links_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; }

# is_swe_link PATH: true if PATH is a symlink to anything in swe-claude
is_swe_link() { [ -L "$1" ] && case $(readlink "$1") in "$ROOT"/*) true ;; *) false ;; esac; }

dry_run=0
claude_md=template/CLAUDE.md
while getopts nc: opt; do
    case $opt in
        n) dry_run=1 ;;
        c) claude_md=$OPTARG ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] || usage

case $claude_md in
    /*|"") warn "-c takes a path relative to $ROOT: $claude_md"; exit 1 ;;
esac
CLAUDE_SRC=$ROOT/$claude_md
[ -f "$CLAUDE_SRC" ] || { warn "no such file: $CLAUDE_SRC"; exit 1; }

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
    excludes="$excludes $dest"
}

# relink SRC DEST: replace $TARGET/DEST, a link to elsewhere in swe-claude, with a link to SRC
relink() {
    local src=$1 dest=$2
    say "relink: $dest was -> $(readlink "$TARGET/$dest")"
    if run rm "$TARGET/$dest"; then
        if [ "$dry_run" -eq 1 ]; then          # nothing really removed, so don't re-check
            say "link: $dest -> $src"
            excludes="$excludes $dest"
        else
            make_link "$src" "$dest"
        fi
    else
        status=1
    fi
}

in_git=0
git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1

is_tracked() {
    [ "$in_git" -eq 1 ] && git -C "$TARGET" ls-files --error-unmatch -- "$1" >/dev/null 2>&1
}

# .claude: never renamed; a project's own .claude is reported and left alone.
if is_swe_link "$TARGET/.claude" && ! links_to "$TARGET/.claude" "$TPL/.claude"; then
    relink "$TPL/.claude" .claude
elif exists "$TARGET/.claude" && ! links_to "$TARGET/.claude" "$TPL/.claude"; then
    warn ".claude already exists in $TARGET; leaving it alone (swe-claude's .claude is NOT linked)"
    status=1
else
    make_link "$TPL/.claude" .claude
fi

# ai-docs, ai-plans: copied once; afterwards they belong to the project.
for name in ai-docs ai-plans; do
    path="$TARGET/$name"
    if is_swe_link "$path"; then
        warn "$name links to $(readlink "$path") (older layout); its contents are shared with"
        warn "  swe-claude. Replace the link with a copy of what it holds, then re-run."
        status=1
    elif exists "$path"; then
        say "ok:   $name already exists; leaving the project's own copy alone"
    else
        say "copy: $TPL/$name -> $name"
        if run cp -R "$TPL/$name" "$path"; then
            excludes="$excludes $name"
        else
            status=1
        fi
    fi
done

# CLAUDE.md: re-point a link to another of our CLAUDE files, or move an
# existing file aside, then link.
c="$TARGET/CLAUDE.md"
if is_swe_link "$c" && ! links_to "$c" "$CLAUDE_SRC"; then
    relink "$CLAUDE_SRC" CLAUDE.md
elif exists "$c" && ! links_to "$c" "$CLAUDE_SRC"; then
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
            if [ "$dry_run" -eq 1 ]; then      # nothing really moved, so don't re-check
                say "link: CLAUDE.md -> $CLAUDE_SRC"
                excludes="$excludes CLAUDE.md"
            else
                make_link "$CLAUDE_SRC" CLAUDE.md
            fi
        else
            status=1
        fi
    fi
else
    make_link "$CLAUDE_SRC" CLAUDE.md
fi

# Keep the installed names out of the project's git status.
if [ "$in_git" -eq 1 ] && [ -n "$excludes" ]; then
    ex=$(git -C "$TARGET" rev-parse --git-path info/exclude)
    case $ex in /*) ;; *) ex="$TARGET/$ex" ;; esac
    prefix=$(git -C "$TARGET" rev-parse --show-prefix)
    for name in $excludes; do
        is_tracked "$name" && continue          # excluding a tracked path does nothing
        # No trailing slash: git sees a symlink as a file, not a directory.
        pat="/$prefix$name"
        grep -qxF "$pat" "$ex" 2>/dev/null && continue
        say "git:  add $pat to $ex"
        if [ "$dry_run" -eq 0 ]; then
            mkdir -p "$(dirname "$ex")" && printf '%s\n' "$pat" >> "$ex"
        fi
    done
fi

exit $status
