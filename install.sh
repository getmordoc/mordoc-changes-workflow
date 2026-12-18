#!/usr/bin/env bash
# Install the changes workflow into a repository: the settings, the templates,
# the skill, a pointer block in AGENTS.md and an import in CLAUDE.md. Everything
# it copies comes from scaffold/repository/, and in a store also from
# scaffold/store/; both have the same layout as the target. It never
# commits anything: what it installs is excluded through .git/info/exclude.
# Run it again to update: the files it owns are overwritten.
#
# Usage: ./install.sh --repo <dir> [--store <dir>]

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# The files to install, laid out as they appear in the target repository. This
# repository's own root can be a target too, so nothing is copied from there.
SCAFFOLD="$SRC/scaffold"
# repository/ goes into every repository; store/ goes on top of it in a store.
REPOSITORY_LAYER="$SCAFFOLD/repository"
STORE_LAYER="$SCAFFOLD/store"
SKILL="changes-workflow"
DIR=".changes-workflow"
START_MARK="<!-- changes-workflow:start -->"
END_MARK="<!-- changes-workflow:end -->"

usage() {
  cat <<EOF
Usage: $(basename "$0") --repo <dir> [--store <dir>]

  --repo <dir>                a repository that is its own store (others can use it too)
  --repo <dir> --store <dir>  a repository that uses that store; the store is set up too

Installs $DIR/ (settings and templates), .agents/skills/$SKILL/ (linked from
.claude/skills/), a pointer block in AGENTS.md and an import in CLAUDE.md. The
files it owns are overwritten; in AGENTS.md and CLAUDE.md only its block and
import line change.
EOF
}

# The value of an option such as --repo, or exit when it is missing.
option_value() {
  if [ $# -lt 2 ] || [ -z "$2" ] || [ "${2#-}" != "$2" ]; then
    echo "$1 needs a folder" >&2; exit 1
  fi
  printf '%s\n' "$2"
}

# The absolute path of a folder, or exit when it is not one.
folder() {
  if [ ! -d "$1" ]; then echo "Error: '$1' is not a folder" >&2; exit 1; fi
  (cd "$1" && pwd -P)
}

# The path from folder $1 to path $2, both absolute, such as ../store/changes.
relative_path() {
  local from="$1" to="$2" up="" rest
  while true; do
    case "$to/" in "$from"/*) break ;; esac
    if [ "$from" = "/" ]; then break; fi
    from="$(dirname "$from")"; up="../$up"
  done
  rest="${to#"$from"}"; rest="${rest#/}"
  rest="$up$rest"; rest="${rest%/}"
  printf '%s\n' "${rest:-.}"
}

parse_arguments() {
  REPO=""; STORE=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --repo) REPO="$(option_value "$@")"; shift ;;
      --repo=*) REPO="${1#--repo=}" ;;
      --store) STORE="$(option_value "$@")"; shift ;;
      --store=*) STORE="${1#--store=}" ;;
      -h|--help) usage; exit 0 ;;
      -*) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
      *) echo "Name the folder with --repo or --store: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
  done

  if [ -z "$REPO" ]; then
    if [ -n "$STORE" ]; then
      echo "--store needs --repo: use --repo <dir> --store <store> for a repository that uses the store," >&2
      echo "or --repo <store> to work in the store itself." >&2
      exit 1
    fi
    usage >&2; exit 1
  fi

  TARGET="$(folder "$REPO")"
  CHANGES="changes"
  CHANGES_ABS=""
  if [ -n "$STORE" ]; then
    STORE="$(folder "$STORE")"
    if [ "$TARGET" = "$STORE" ]; then
      echo "Error: --repo and --store are the same folder; use --repo alone" >&2; exit 1
    fi
    CHANGES="$(relative_path "$TARGET" "$STORE/changes")"
    CHANGES_ABS="$STORE/changes"
    # A mistyped store path would easily go unnoticed.
    if ! git -C "$STORE" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      echo "Warning: the store $STORE is not a git repository; check the --store path."
    fi
  fi
  local f
  for f in "$TARGET" "$STORE"; do
    case "$f/" in "$SCAFFOLD"/*)
      echo "Error: cannot install into scaffold/, the source of the installed files" >&2; exit 1 ;;
    esac
  done
}

# A file from the scaffold with {{STORE}} and {{REPOSITORY}} filled in. The
# values are read from the environment, so no character in them is special.
render_template() {
  STORE_VALUE="$CHANGES" REPOSITORY_VALUE="$(basename "$TARGET")" awk '
    function fill(line, key, value,   i) {
      while ((i = index(line, key)) > 0)
        line = substr(line, 1, i - 1) value substr(line, i + length(key))
      return line
    }
    {
      $0 = fill($0, "{{STORE}}", ENVIRON["STORE_VALUE"])
      print fill($0, "{{REPOSITORY}}", ENVIRON["REPOSITORY_VALUE"])
    }
  ' "$1" > "$2"
}

# The settings the skill reads. Every repository, the store too, has a name in
# the store: its folder name.
write_config() {
  mkdir -p "$TARGET/$DIR"
  render_template "$REPOSITORY_LAYER/$DIR/config.yml" "$TARGET/$DIR/config.yml"
  echo "  write    $DIR/config.yml"
}

# The path of a repository in a store's repositories.yml, as written there:
# relative to the store's root folder, absolute, or starting with ~.
repository_path() {
  local file="$1/$DIR/repositories.yml"
  [ -f "$file" ] || return 0
  awk -v n="$2" '
    index($0, n ":") == 1 {
      path = substr($0, length(n) + 2); sub(/^[[:space:]]*/, "", path)
      sub(/[[:space:]]*$/, "", path); gsub(/^"|"$/, "", path)
      print path; exit
    }
  ' "$file"
}

# The absolute path of an entry in repositories.yml, or nothing when its
# folder doesn't exist.
resolve_entry() {
  local root="$1" path="$2"
  case "$path" in
    "~"|"~/"*) path="$HOME${path#\~}" ;;
    /*) ;;
    *) path="$root/$path" ;;
  esac
  (cd "$path" 2>/dev/null && pwd -P) || true
}

# How the store's map knows a repository folder: new (not in the map), same
# (already linked), moved (its old folder no longer exists) or clash (the name
# belongs to another folder that still exists).
repository_state() {
  local root="$1" folder="$2" path old
  path="$(repository_path "$root" "$(basename "$folder")")"
  [ -n "$path" ] || { echo new; return 0; }
  old="$(resolve_entry "$root" "$path")"
  if [ -z "$old" ]; then echo moved
  elif [ "$old" = "$folder" ]; then echo same
  else echo clash
  fi
}

# Repository names come from folder names, so they can clash. Check them
# before anything is installed, so a clash changes nothing.
check_repository_names() {
  local root="${STORE:-$TARGET}" folder name
  for folder in "$root" "$TARGET"; do
    [ "$(repository_state "$root" "$folder")" = clash ] || continue
    name="$(basename "$folder")"
    echo "Error: the store already links $name to $(repository_path "$root" "$name"), another folder." >&2
    echo "Rename one of the folders, or remove $name from $root/$DIR/repositories.yml." >&2
    exit 1
  done
}

# Link a repository folder in the store's repositories.yml. Only its own line
# changes, so everything else in the file is kept.
link_repository() {
  local root="$1" folder="$2" file="$1/$DIR/repositories.yml" name path tmp
  name="$(basename "$folder")"
  path="$(relative_path "$root" "$folder")"
  case "$(repository_state "$root" "$folder")" in
    same) return 0 ;;
    moved) echo "Warning: the store linked $name to $(repository_path "$root" "$name"), which no longer exists. It now links to $path." ;;
    clash) echo "Error: the store already links $name to another folder." >&2; exit 1 ;;
  esac
  tmp="$(mktemp)"
  awk -v n="$name" -v line="$name: \"$path\"" '
    index($0, n ":") == 1 { print line; done = 1; next }
    { print }
    END { if (!done) print line }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"   # keeps the file's permissions
  rm -f "$tmp"
  echo "  link     $name in the store's $DIR/repositories.yml"
}

# A repository installed without --store is a store: it gets the store layer
# and links itself.
install_store_layer() {
  [ -z "$STORE" ] || return 0
  local file="$TARGET/$DIR/repositories.yml"
  if [ ! -e "$file" ]; then
    cp "$STORE_LAYER/$DIR/repositories.yml" "$file"
    echo "  create   $DIR/repositories.yml"
  fi
  link_repository "$TARGET" "$TARGET"
}

# Replace a folder the script owns with a fresh copy, so files that are no
# longer part of the workflow disappear too.
replace_folder() {
  local src="$1" rel="$2"
  rm -rf "${TARGET:?}/$rel"
  mkdir -p "$(dirname "$TARGET/$rel")"
  cp -R "$src" "$TARGET/$rel"
  find "$TARGET/$rel" -name .DS_Store -delete
  echo "  copy     $rel/"
}

copy_skill_and_templates() {
  replace_folder "$REPOSITORY_LAYER/.agents/skills/$SKILL" ".agents/skills/$SKILL"
  replace_folder "$REPOSITORY_LAYER/$DIR/templates" "$DIR/templates"
}

# AGENTS.md gets the pointer block from scaffold/repository/AGENTS.md: a new
# file gets only the block; in an existing one the block is replaced or added,
# and everything else is kept.
add_agents_block() {
  local dst="$TARGET/AGENTS.md" block tmp
  block="$(awk -v s="$START_MARK" -v e="$END_MARK" '
    $0 == s { inside = 1 }
    inside { print }
    $0 == e { inside = 0 }
  ' "$REPOSITORY_LAYER/AGENTS.md")"

  if [ ! -e "$dst" ]; then
    printf '%s\n' "$block" > "$dst"
    echo "  create   AGENTS.md (pointer block only)"
  elif grep -qxF "$START_MARK" "$dst" && grep -qxF "$END_MARK" "$dst"; then
    tmp="$(mktemp)"
    printf '%s\n' "$block" > "$tmp.block"
    awk -v s="$START_MARK" -v e="$END_MARK" -v bf="$tmp.block" '
      $0 == s { while ((getline line < bf) > 0) print line; skipping = 1; next }
      skipping && $0 == e { skipping = 0; next }
      !skipping { print }
    ' "$dst" > "$tmp"
    cat "$tmp" > "$dst"   # keeps the file's permissions
    rm -f "$tmp" "$tmp.block"
    echo "  update   AGENTS.md (pointer block replaced; rest kept)"
  else
    {
      if [ -s "$dst" ] && [ -n "$(tail -c 1 "$dst")" ]; then echo; fi
      echo
      printf '%s\n' "$block"
    } >> "$dst"
    echo "  update   AGENTS.md (pointer block added at the end; rest kept)"
  fi
}

# CLAUDE.md imports AGENTS.md; its other content is kept.
add_claude_import() {
  local dst="$TARGET/CLAUDE.md" tmp
  if [ ! -e "$dst" ]; then
    cp "$REPOSITORY_LAYER/CLAUDE.md" "$dst"
    echo "  create   CLAUDE.md"
  elif ! grep -qxF '@AGENTS.md' "$dst"; then
    tmp="$(mktemp)"
    { printf '@AGENTS.md\n\n'; cat "$dst"; } > "$tmp"
    cat "$tmp" > "$dst"   # keeps the file's permissions
    rm -f "$tmp"
    echo "  update   CLAUDE.md (@AGENTS.md import added; rest kept)"
  fi
}

# .claude/skills/<skill> -> ../../.agents/skills/<skill>, relative so it works
# wherever the repository is.
link_skill() {
  local link="$TARGET/.claude/skills/$SKILL"
  rm -rf "$link"
  mkdir -p "$TARGET/.claude/skills"
  ln -s "../../.agents/skills/$SKILL" "$link"
  echo "  link     .claude/skills/$SKILL"
}

# Keep what this script installs out of git, privately, in .git/info/exclude.
# An AGENTS.md or CLAUDE.md that existed before belongs to the repository and
# is not excluded: only its pointer block and import line end up in git.
exclude_from_git() {
  if ! git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "  note     not a git repository; nothing excluded"
    return 0
  fi
  local file p path patterns="/$DIR/ /.agents/skills/$SKILL/ /.claude/skills/$SKILL"
  # --git-path also works for worktrees and submodules.
  file="$(git -C "$TARGET" rev-parse --git-path info/exclude)"
  case "$file" in /*) ;; *) file="$TARGET/$file" ;; esac
  [ "$AGENTS_EXISTED" -eq 0 ] && patterns="/AGENTS.md $patterns"
  [ "$CLAUDE_EXISTED" -eq 0 ] && patterns="/CLAUDE.md $patterns"

  mkdir -p "$(dirname "$file")"
  grep -qsxF '# changes-workflow (added by install.sh)' "$file" || {
    if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then echo; fi
    echo '# changes-workflow (added by install.sh)'
  } >> "$file"
  for p in $patterns; do
    path="${p#/}"; path="${path%/}"
    if [ -n "$(git -C "$TARGET" ls-files -- "$path" | head -n 1)" ]; then
      echo "  note     $path is tracked by git, so it can't be excluded; remove it from git to keep it local"
    elif ! grep -qsxF -- "$p" "$file"; then
      echo "$p" >> "$file"
      echo "  exclude  $p"
    fi
  done
}

# The store as its own store, so an agent can work in it too.
install_store() {
  [ -n "$STORE" ] || return 0
  echo
  echo "Setting up the store itself"
  CHANGES_WORKFLOW_IN_STORE=1 "$SRC/install.sh" --repo "$STORE"
  link_repository "$STORE" "$TARGET"
}

print_next_steps() {
  [ -z "${CHANGES_WORKFLOW_IN_STORE:-}" ] || return 0
  echo
  echo "Next steps:"
  echo "  1. Review $DIR/, AGENTS.md and .agents/skills/$SKILL/."
  if [ -n "$STORE" ]; then
    echo "  2. Make sure your agent has access to this repository and to the store:"
    echo "       $TARGET"
    echo "       $CHANGES_ABS"
    echo "     When it plans a change in the store, it also needs the repositories the change touches."
    echo "  3. To start a change, start your agent in the store and describe the change:"
    echo "       $STORE"
  else
    echo "  2. Make sure your agent has access to this repository:"
    echo "       $TARGET"
    echo "  3. To start a change, start your agent in this repository and describe the change."
  fi
}

parse_arguments "$@"
check_repository_names
AGENTS_EXISTED=0; [ -e "$TARGET/AGENTS.md" ] && AGENTS_EXISTED=1
CLAUDE_EXISTED=0; [ -e "$TARGET/CLAUDE.md" ] && CLAUDE_EXISTED=1

echo "Installing the changes workflow into $TARGET"
write_config
install_store_layer
copy_skill_and_templates
add_agents_block
add_claude_import
link_skill
exclude_from_git
install_store
print_next_steps
