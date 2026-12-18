#!/usr/bin/env bash
# Installs the changes workflow into a repository. It copies the skill and the
# templates, writes the settings, adds a block to AGENTS.md and makes CLAUDE.md
# load AGENTS.md. Every file comes from install/repository/. A store also gets
# the files in install/store/. Both folders have the same layout as the
# repository that the script installs into.
#
# The script never commits anything. It adds the files that it installs to
# .git/info/exclude, so git ignores them. To update an installed repository,
# run the script again. It overwrites the files that it owns.
#
# Usage: ./install.sh --repo <dir> [--store <dir>]

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# The files to install, laid out as they appear in the target repository. This
# repository's own root can be a target too, so nothing is copied from there.
INSTALL_FILES="$SRC/install"
# repository/ goes into every repository. store/ goes on top of it in a store.
REPOSITORY_LAYER="$INSTALL_FILES/repository"
STORE_LAYER="$INSTALL_FILES/store"
SKILL="changes-workflow"
DIR=".changes-workflow"
START_MARK="<!-- changes-workflow:start -->"
END_MARK="<!-- changes-workflow:end -->"

usage() {
  cat <<EOF
Usage: $(basename "$0") --repo <dir> [--store <dir>]

  --repo <dir>                Install a repository that is its own store. Other
                              repositories can use it as their store too.
  --repo <dir> --store <dir>  Install a repository that uses the store in <dir>.
                              The script also installs the store.

The script copies the skill to .agents/skills/$SKILL/ and links
it from .claude/skills/. It writes the settings and the templates to
$DIR/, adds a block to AGENTS.md and makes CLAUDE.md load
AGENTS.md. When you run it again, it overwrites the files that it owns. In
AGENTS.md and CLAUDE.md, it changes only its own block and line.
EOF
}

# Prints the value of an option such as --repo. Exits when the value is missing.
option_value() {
  if [ $# -lt 2 ] || [ -z "$2" ] || [ "${2#-}" != "$2" ]; then
    echo "Error: $1 needs a folder." >&2; exit 1
  fi
  printf '%s\n' "$2"
}

# Prints the absolute path of a folder. Exits when the path isn't a folder.
folder() {
  if [ ! -d "$1" ]; then echo "Error: '$1' isn't a folder." >&2; exit 1; fi
  (cd "$1" && pwd -P)
}

# Prints the path from folder $1 to path $2, such as ../store/changes. Both
# paths must be absolute.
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
      --repo=*) REPO="$(option_value --repo "${1#--repo=}")" ;;
      --store) STORE="$(option_value "$@")"; shift ;;
      --store=*) STORE="$(option_value --store "${1#--store=}")" ;;
      -h|--help) usage; exit 0 ;;
      -*) echo "Error: unknown option $1." >&2; usage >&2; exit 1 ;;
      *) echo "Error: unexpected argument $1. Name each folder with --repo or --store." >&2; usage >&2; exit 1 ;;
    esac
    shift
  done

  if [ -z "$REPO" ]; then
    if [ -n "$STORE" ]; then
      echo "Error: --store needs --repo. To install a repository that uses a store, use --repo <dir> --store <store>." >&2
      echo "To install only the store, use --repo <store>." >&2
      exit 1
    fi
    usage >&2; exit 1
  fi

  TARGET="$(folder "$REPO")"
  CHANGES="changes"
  if [ -n "$STORE" ]; then
    STORE="$(folder "$STORE")"
    if [ "$TARGET" = "$STORE" ]; then
      echo "Error: --repo and --store are the same folder. To install a store, use --repo alone." >&2; exit 1
    fi
    CHANGES="$(relative_path "$TARGET" "$STORE/changes")"
    # A mistyped store path would easily go unnoticed.
    if ! git -C "$STORE" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      echo "Warning: the store $STORE isn't a git repository. Check the --store path."
    fi
  fi
  local f
  for f in "$TARGET" "$STORE"; do
    case "$f/" in "$INSTALL_FILES"/*)
      echo "Error: --repo and --store can't point into install/, because that folder holds the files that the script installs." >&2; exit 1 ;;
    esac
  done
}

# Copies file $1 to $2 and fills in {{STORE}} and {{REPOSITORY}}. awk reads the
# values from the environment, so no character in them has a special meaning.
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

# Writes the settings that the skill reads. Every repository, including the
# store, has a name in the store, which is its folder name.
write_config() {
  mkdir -p "$TARGET/$DIR"
  render_template "$REPOSITORY_LAYER/$DIR/config.yml" "$TARGET/$DIR/config.yml"
  echo "  write    $DIR/config.yml"
}

# Prints the path of repository $2 in the repositories.yml of store $1, as it is
# written there. The path is relative to the store's root folder, absolute, or
# starts with ~.
repository_path() {
  local file="$1/$DIR/repositories.yml"
  [ -f "$file" ] || return 0
  NAME="$2" awk '
    index($0, ENVIRON["NAME"] ":") == 1 {
      path = substr($0, length(ENVIRON["NAME"]) + 2); sub(/^[[:space:]]*/, "", path)
      sub(/[[:space:]]*$/, "", path); gsub(/^"|"$/, "", path)
      print path; exit
    }
  ' "$file"
}

# Prints the absolute path of an entry in repositories.yml. Prints nothing when
# the entry's folder doesn't exist.
resolve_entry() {
  local root="$1" path="$2"
  case "$path" in
    "~"|"~/"*) path="$HOME${path#\~}" ;;
    /*) ;;
    *) path="$root/$path" ;;
  esac
  (cd "$path" 2>/dev/null && pwd -P) || true
}

# Prints how the store's repositories.yml knows a repository folder:
# - new: the folder's name isn't in the file.
# - same: the name already links to this folder.
# - moved: the name links to a folder that no longer exists.
# - clash: the name links to another folder that still exists.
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

# Repository names come from folder names, so two folders can have the same
# name. This check runs before anything is installed, so a clash changes nothing.
check_repository_names() {
  local root="${STORE:-$TARGET}" folder name
  for folder in "$root" "$TARGET"; do
    [ "$(repository_state "$root" "$folder")" = clash ] || continue
    name="$(basename "$folder")"
    echo "Error: the store already links $name to another folder, $(repository_path "$root" "$name")." >&2
    echo "Rename one of the folders, or remove $name from $root/$DIR/repositories.yml." >&2
    exit 1
  done
}

# Links a repository folder in the store's repositories.yml. Only the
# repository's own line changes, so the rest of the file is kept.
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
  NAME="$name" LINE="$name: \"$path\"" awk '
    index($0, ENVIRON["NAME"] ":") == 1 { print ENVIRON["LINE"]; done = 1; next }
    { print }
    END { if (!done) print ENVIRON["LINE"] }
  ' "$file" > "$tmp"
  replace_contents "$file" "$tmp"
  echo "  link     $name in the store's $DIR/repositories.yml"
}

# A repository that you install without --store is a store. It gets the store
# layer, and its repositories.yml links to the store itself.
install_store_layer() {
  [ -z "$STORE" ] || return 0
  local file="$TARGET/$DIR/repositories.yml"
  if [ ! -e "$file" ]; then
    cp "$STORE_LAYER/$DIR/repositories.yml" "$file"
    echo "  create   $DIR/repositories.yml"
  fi
  link_repository "$TARGET" "$TARGET"
}

# Replaces the contents of file $1 with file $2, and removes $2. Writing into
# the file, instead of moving $2 over it, keeps the file's permissions.
replace_contents() {
  cat "$2" > "$1"
  rm -f "$2"
}

# Replaces a folder that the script owns with a fresh copy. Files that are no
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

# Adds the block from install/repository/AGENTS.md to AGENTS.md. A new file
# gets only the block. In an existing file, the script replaces the block or
# adds it at the end, and keeps everything else.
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
    rm -f "$tmp.block"
    replace_contents "$dst" "$tmp"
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

# Makes CLAUDE.md load AGENTS.md, and keeps the rest of CLAUDE.md.
add_claude_import() {
  local dst="$TARGET/CLAUDE.md" tmp
  if [ ! -e "$dst" ]; then
    cp "$REPOSITORY_LAYER/CLAUDE.md" "$dst"
    echo "  create   CLAUDE.md"
  elif ! grep -qxF '@AGENTS.md' "$dst"; then
    tmp="$(mktemp)"
    { printf '@AGENTS.md\n\n'; cat "$dst"; } > "$tmp"
    replace_contents "$dst" "$tmp"
    echo "  update   CLAUDE.md (@AGENTS.md import added; rest kept)"
  fi
}

# Links .claude/skills/<skill> to ../../.agents/skills/<skill>. The link is
# relative, so it keeps working when the repository moves.
link_skill() {
  local link="$TARGET/.claude/skills/$SKILL"
  rm -rf "$link"
  mkdir -p "$TARGET/.claude/skills"
  ln -s "../../.agents/skills/$SKILL" "$link"
  echo "  link     .claude/skills/$SKILL"
}

# Keeps the installed files out of git by listing them in .git/info/exclude,
# which only exists on this machine. An AGENTS.md or CLAUDE.md that existed
# before belongs to the repository, so the script doesn't exclude it. Git then
# shows only the block and the line that the script added.
exclude_from_git() {
  if ! git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "  note     This folder isn't a git repository, so nothing is excluded from git."
    return 0
  fi
  local file p path patterns="/$DIR/ /.agents/skills/$SKILL/ /.claude/skills/$SKILL"
  # --git-path also finds the right file in worktrees and submodules.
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
      echo "  note     Git already tracks $path, so it can't be excluded. To keep it local, remove it from git."
    elif ! grep -qsxF -- "$p" "$file"; then
      echo "$p" >> "$file"
      echo "  exclude  $p"
    fi
  done
}

# Installs the store as its own store, so an agent can work in it too, and
# links this repository in the store's repositories.yml.
install_store() {
  [ -n "$STORE" ] || return 0
  echo
  echo "Setting up the store in $STORE"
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
    echo "       $STORE"
    echo "     When it plans a change in the store, it also needs access to the repositories in the store's $DIR/repositories.yml."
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
