#!/usr/bin/env bash
# Tests install.sh in throwaway repositories: a store, repositories that use it,
# and a repository that is its own store. Run: tests/install.sh
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCAFFOLD="$SRC/scaffold"
T="$(mktemp -d)"
TP="$(cd "$T" && pwd -P)"   # the physical path, as install.sh prints it
trap 'rm -rf "$T"' EXIT
FAILED=0
newrepo() { mkdir -p "$T/$1"; git -C "$T/$1" init -q; }
ok() { if eval "$2" 2>/dev/null; then echo "ok:   $1"; else echo "FAIL: $1"; FAILED=$((FAILED + 1)); fi; }
for d in store web-app docs-site single; do newrepo $d; done

ok "syntax" 'bash -n "$SRC/install.sh"'
ok "removed option --dry-run is unknown" '! "$SRC/install.sh" --dry-run --repo "$T/web-app" --store "$T/store" </dev/null >/dev/null 2>&1'
ok "--store alone is refused" '! "$SRC/install.sh" --store "$T/store" </dev/null >/dev/null 2>&1'
ok "installing into scaffold/ is refused" '! "$SRC/install.sh" --repo "$SCAFFOLD" </dev/null >/dev/null 2>&1 && ! "$SRC/install.sh" --repo "$SCAFFOLD/.agents" </dev/null >/dev/null 2>&1'

echo "=== code repo"
"$SRC/install.sh" --repo "$T/web-app" --store "$T/store" </dev/null >/dev/null
cat "$T/web-app/.changes-workflow/config.yml"
ok "settings: store path" 'grep -qxF "store: \"../store/changes\"" "$T/web-app/.changes-workflow/config.yml"'
ok "settings: repository name" 'grep -qxF "repository: \"web-app\"" "$T/web-app/.changes-workflow/config.yml"'
ok "templates identical to the source" 'diff -r "$SCAFFOLD/.changes-workflow/templates" "$T/web-app/.changes-workflow/templates" >/dev/null'
ok "no changes folder in code repo" '[ ! -d "$T/web-app/changes" ]'
ok "the store is set up as its own store" '[ "$(grep -v "^#" "$T/store/.changes-workflow/config.yml" | tr "\n" " ")" = "store: \"changes\" repository: \"store\" " ]'
ok "the store has the skill and templates" '[ -f "$T/store/.agents/skills/changes-workflow/SKILL.md" ] && diff -r "$SCAFFOLD/.changes-workflow/templates" "$T/store/.changes-workflow/templates" >/dev/null'
ok "git sees nothing in the store (all excluded)" '[ -z "$(git -C "$T/store" status --porcelain)" ]'
ok "no Claude settings written, repo or store" '[ ! -e "$T/web-app/.claude/settings.local.json" ] && [ ! -e "$T/store/.claude/settings.local.json" ]'
out="$("$SRC/install.sh" --repo "$T/web-app" --store "$T/store" </dev/null)"
ok "next steps: access to the repository and the store" 'printf "%s\n" "$out" | grep -qxF "       $TP/web-app" && printf "%s\n" "$out" | grep -qxF "       $TP/store/changes"'
ok "next steps: start a change in the store" 'printf "%s\n" "$out" | grep -q "start your agent in the store" && printf "%s\n" "$out" | grep -qxF "       $TP/store"'

echo "=== working in the store itself"
"$SRC/install.sh" --repo "$T/store" </dev/null >/dev/null
ok "store settings: store: changes and repository: store" '[ "$(grep -v "^#" "$T/store/.changes-workflow/config.yml" | tr "\n" " ")" = "store: \"changes\" repository: \"store\" " ]'
ok "git sees nothing in the store (all excluded)" '[ -z "$(git -C "$T/store" status --porcelain)" ]'
ok "AGENTS.md is only the pointer block" '[ "$(head -1 "$T/web-app/AGENTS.md")" = "<!-- changes-workflow:start -->" ] && [ "$(wc -l < "$T/web-app/AGENTS.md" | tr -d " ")" = 4 ]'
ok "skill identical to the source" 'diff -r "$SCAFFOLD/.agents/skills/changes-workflow" "$T/web-app/.agents/skills/changes-workflow" >/dev/null'
ok "git sees nothing (all excluded)" '[ -z "$(git -C "$T/web-app" status --porcelain)" ]'
"$SRC/install.sh" --repo "$T/web-app" --store "$T/store" </dev/null >/dev/null
ok "rerun changes nothing, repo and store" '[ -z "$(git -C "$T/web-app" status --porcelain)$(git -C "$T/store" status --porcelain)" ] && [ "$(wc -l < "$T/web-app/AGENTS.md" | tr -d " ")" = 4 ] && [ "$(grep -c "^/" "$T/web-app/.git/info/exclude")" = 5 ]'
ok "next steps shown once" '[ "$("$SRC/install.sh" --repo "$T/web-app" --store "$T/store" </dev/null | grep -c "^Next steps:")" = 1 ]'

echo "=== code repo with committed AGENTS.md and CLAUDE.md"
printf '# Our rules\n- Be kind.\n' > "$T/docs-site/AGENTS.md"; printf '# Docs\n' > "$T/docs-site/CLAUDE.md"
git -C "$T/docs-site" add AGENTS.md CLAUDE.md; git -C "$T/docs-site" -c user.name=t -c user.email=t@t commit -qm init
"$SRC/install.sh" --repo "$T/docs-site" --store "$T/store" </dev/null >/dev/null
ok "own rules kept" 'head -1 "$T/docs-site/AGENTS.md" | grep -q "Our rules"'
ok "pointer block added" 'grep -qxF "<!-- changes-workflow:start -->" "$T/docs-site/AGENTS.md"'
ok "git shows only AGENTS.md and CLAUDE.md as changed" '[ "$(git -C "$T/docs-site" status --porcelain | sort | tr "\n" " ")" = " M AGENTS.md  M CLAUDE.md " ]'
ok "repository name is the folder name" 'grep -qxF "repository: \"docs-site\"" "$T/docs-site/.changes-workflow/config.yml"'

echo "=== an AGENTS.md with an older pointer block -> block replaced"
newrepo old
printf '# Rules\n\n<!-- changes-workflow:start -->\n## Change documentation\n- OLD RULE\n<!-- changes-workflow:end -->\n' > "$T/old/AGENTS.md"
"$SRC/install.sh" --repo "$T/old" --store "$T/store" </dev/null >/dev/null
ok "old block replaced" '! grep -q "OLD RULE" "$T/old/AGENTS.md" && grep -q "## Changes workflow" "$T/old/AGENTS.md"'

echo "=== changed and extra files in the skill and templates are overwritten"
echo "local edit" >> "$T/web-app/.agents/skills/changes-workflow/workflow.md"
echo "changed" >> "$T/web-app/.changes-workflow/templates/qa.md"
echo "old" > "$T/web-app/.agents/skills/changes-workflow/planning.md"
echo "old" > "$T/web-app/.changes-workflow/templates/old.md"
"$SRC/install.sh" --repo "$T/web-app" --store "$T/store" </dev/null >/dev/null
ok "old skill file removed" '[ ! -e "$T/web-app/.agents/skills/changes-workflow/planning.md" ]'
ok "old template removed" '[ ! -e "$T/web-app/.changes-workflow/templates/old.md" ]'
ok "changed skill file overwritten" 'cmp -s "$SCAFFOLD/.agents/skills/changes-workflow/workflow.md" "$T/web-app/.agents/skills/changes-workflow/workflow.md"'
ok "changed template overwritten" 'cmp -s "$SCAFFOLD/.changes-workflow/templates/qa.md" "$T/web-app/.changes-workflow/templates/qa.md"'
ok "current skill files kept" 'diff -r "$SCAFFOLD/.agents/skills/changes-workflow" "$T/web-app/.agents/skills/changes-workflow" >/dev/null'

echo "=== self-contained repo"
out="$("$SRC/install.sh" --repo "$T/single" </dev/null)"
ok "next steps: access to the repository only" 'printf "%s\n" "$out" | grep -qxF "       $TP/single" && ! printf "%s\n" "$out" | grep -q "and to the store"'
ok "next steps: start a change in this repository" 'printf "%s\n" "$out" | grep -q "start your agent in this repository"'
ok "settings: store: changes and its repository" '[ "$(grep -v "^#" "$T/single/.changes-workflow/config.yml" | tr "\n" " ")" = "store: \"changes\" repository: \"single\" " ]'
ok "has the templates" '[ -f "$T/single/.changes-workflow/templates/tasks.md" ]'
ok "git sees nothing (all excluded)" '[ -z "$(git -C "$T/single" status --porcelain)" ]'

echo "=== a repo that uses a code repo as its store"
newrepo other
"$SRC/install.sh" --repo "$T/other" --store "$T/single" </dev/null >/dev/null
ok "settings point to the code repo's changes" 'grep -qxF "store: \"../single/changes\"" "$T/other/.changes-workflow/config.yml" && grep -qxF "repository: \"other\"" "$T/other/.changes-workflow/config.yml"'

echo "=== this repository as its own target"
# A copy of the working tree, so the real repository isn't changed.
mkdir -p "$T/self"
(cd "$SRC" && git ls-files -co --exclude-standard | tar -cf - -T -) | (cd "$T/self" && tar -xf -)
git -C "$T/self" init -q && git -C "$T/self" add -A && git -C "$T/self" -c user.name=t -c user.email=t@t commit -qm init
"$T/self/install.sh" --repo "$T/self" </dev/null >/dev/null
ok "self-install is allowed and installs the skill" '[ -f "$T/self/.agents/skills/changes-workflow/SKILL.md" ] && [ -f "$T/self/.claude/skills/changes-workflow/SKILL.md" ]'
ok "self-install leaves scaffold/ unchanged" 'diff -r "$SCAFFOLD" "$T/self/scaffold" >/dev/null'
ok "self-install: git sees nothing (block already in AGENTS.md)" '[ -z "$(git -C "$T/self" status --porcelain)" ]'

echo "=== installed files come only from scaffold/"
sed -i.bak "s/^## Changes workflow$/ROOT ONLY/" "$T/self/AGENTS.md" && rm -f "$T/self/AGENTS.md.bak"
echo "root only" >> "$T/self/.agents/skills/changes-workflow/workflow.md"
echo "root only" > "$T/self/.changes-workflow/templates/root-only.md"
newrepo from-copy
"$T/self/install.sh" --repo "$T/from-copy" </dev/null >/dev/null
ok "AGENTS.md block comes from scaffold/" '! grep -q "ROOT ONLY" "$T/from-copy/AGENTS.md" && grep -q "## Changes workflow" "$T/from-copy/AGENTS.md"'
ok "skill and templates come from scaffold/" 'diff -r "$SCAFFOLD/.agents/skills/changes-workflow" "$T/from-copy/.agents/skills/changes-workflow" >/dev/null && diff -r "$SCAFFOLD/.changes-workflow/templates" "$T/from-copy/.changes-workflow/templates" >/dev/null'

echo "=== warnings and temporary files"
mkdir -p "$T/not-a-repo"; newrepo scratch
ok "warns when the store is not a git repository" '"$SRC/install.sh" --repo "$T/scratch" --store "$T/not-a-repo" </dev/null | grep -q "is not a git repository; check the --store path"'
before=$(ls "${TMPDIR:-/tmp}" | wc -l)
"$SRC/install.sh" --repo "$T/docs-site" --store "$T/store" </dev/null >/dev/null
after=$(ls "${TMPDIR:-/tmp}" | wc -l)
ok "no temporary files left behind" '[ "$before" = "$after" ]'

echo
if [ "$FAILED" -gt 0 ]; then echo "$FAILED check(s) failed."; exit 1; fi
echo "All checks passed."
