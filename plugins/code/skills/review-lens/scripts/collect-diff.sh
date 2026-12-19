#!/usr/bin/env bash
# Read-only git diff packager -> handover.md + files.txt (+ diff.patch if truncated).
# Usage: collect-diff.sh --scope <spec> [--out <dir>] [--max-lines <n>]
#   --scope <spec>   Required: HEAD, --staged, A...B, A..B, or <rev>.
#   --out <dir>      Output folder (default: fresh mktemp dir).
#   --max-lines <n>  Max embedded diff lines in handover.md (default: 4000; 0 = uncapped).

set -euo pipefail

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

scope="" out="" max_lines=4000
while [ $# -gt 0 ]; do
  case "$1" in
    --scope)     [ $# -ge 2 ] || die "--scope needs a value"; scope="$2"; shift 2 ;;
    --out)       [ $# -ge 2 ] || die "--out needs a value"; out="$2"; shift 2 ;;
    --max-lines) [ $# -ge 2 ] || die "--max-lines needs a value"
                 [[ "$2" =~ ^[0-9]+$ ]] || die "--max-lines must be a non-negative integer"
                 max_lines="$2"; shift 2 ;;
    -h|--help)   sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *)           die "unknown argument: $1" ;;
  esac
done

[ -n "$scope" ] || die "--scope is required (e.g. HEAD, --staged, main...HEAD)"
[ -z "$out" ] || [[ "$out" = /* ]] || out="$(pwd)/$out"
repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

log_range="" include_untracked=0 diff_args=()
case "$scope" in
  --staged|--cached) diff_args=(--cached) ;;
  -*)                die "invalid scope: $scope" ;;
  HEAD)              diff_args=(HEAD); include_untracked=1 ;;
  *...*)             diff_args=("$scope"); log_range="${scope%%...*}..${scope#*...}" ;;
  *..*)              diff_args=("$scope"); log_range="$scope" ;;
  *)                 diff_args=("$scope"); log_range="${scope}..HEAD"; include_untracked=1 ;;
esac

diff_tmp=$(mktemp) files_tmp=$(mktemp) stat_tmp=$(mktemp) commits_tmp=$(mktemp)
trap 'rm -f "$diff_tmp" "$files_tmp" "$stat_tmp" "$commits_tmp"' EXIT

git diff --no-ext-diff --no-color "${diff_args[@]}" -- >"$diff_tmp"
git diff --no-ext-diff --no-color --name-status "${diff_args[@]}" -- >"$files_tmp"
git diff --no-ext-diff --no-color --stat "${diff_args[@]}" -- >"$stat_tmp"
if [ -n "$log_range" ]; then
  git log --no-color --oneline "$log_range" >"$commits_tmp"
fi

untracked_count=0 untracked_list=""
if [ "$include_untracked" -eq 1 ]; then
  while IFS= read -r -d '' file; do
    untracked_count=$((untracked_count + 1))
    printf '??\t%s\n' "$file" >>"$files_tmp"
    untracked_list+="  ${file}"$'\n'
    if [ -L "$file" ]; then
      target=$(readlink "$file")
      printf 'diff --git a/%s b/%s\nnew file mode 120000\n--- /dev/null\n+++ b/%s\n@@ -0,0 +1 @@\n+%s\n' \
        "$file" "$file" "$file" "$target" >>"$diff_tmp"
    elif [ ! -d "$file" ]; then
      rc=0
      git diff --no-ext-diff --no-color --no-index -- /dev/null "$file" >>"$diff_tmp" || rc=$?
      [ "$rc" -le 1 ] || die "git diff --no-index failed on ${file} (exit ${rc})"
    fi
  done < <(git ls-files -z --others --exclude-standard)
fi

if [ -n "$out" ]; then
  mkdir -p "$out"; out=$(cd "$out" && pwd)
else
  tmp_base="${TMPDIR:-/tmp}"
  out=$(mktemp -d "${tmp_base%/}/aitools.diff.XXXXXX")
fi

file_list_limit=50
total_files=$(wc -l <"$files_tmp")
diff_lines=$(wc -l <"$diff_tmp")
files_file="$out/files.txt"
cp "$files_tmp" "$files_file"

empty=0
if [ "$total_files" -eq 0 ] && [ "$diff_lines" -eq 0 ]; then empty=1; fi
diff_patch=""
if [ "$max_lines" -gt 0 ] && [ "$diff_lines" -gt "$max_lines" ]; then
  diff_patch="$out/diff.patch"
  cp "$diff_tmp" "$diff_patch"
fi

fence="~~~~~"
while grep -qF "$fence" "$diff_tmp" "$commits_tmp" "$files_tmp" "$stat_tmp" 2>/dev/null; do
  fence="${fence}~"
done

handover="$out/handover.md"
{
  printf '# Diff handover\n\n- repo: `%s`\n- scope: `%s`\n- generated: %s\n- changed files: %s\n- diff lines: %s\n- untracked: %s\n' \
    "$repo_root" "$scope" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$total_files" "$diff_lines" "$untracked_count"
  if [ "$total_files" -gt "$file_list_limit" ]; then
    printf -- '- full file list: `%s`\n' "$files_file"
  fi
  if [ -n "$diff_patch" ]; then
    printf -- '- full diff (truncated at %s lines below): `%s`\n' "$max_lines" "$diff_patch"
  fi
  if [ "$empty" -eq 1 ]; then
    printf '\nNo changes in scope.\n'
  else
    if [ -s "$commits_tmp" ]; then
      printf '\n## Commits (%s)\n\n%s\n' "$log_range" "$fence"
      cat "$commits_tmp"
      printf '%s\n' "$fence"
    fi
    printf '\n## Changed files\n\n%s\n' "$fence"
    head -n "$file_list_limit" "$files_tmp"
    if [ "$total_files" -gt "$file_list_limit" ]; then
      printf '... %s more, see %s\n' "$((total_files - file_list_limit))" "$files_file"
    fi
    printf '%s\n\n## Stat\n\n%s\n' "$fence" "$fence"
    cat "$stat_tmp"
    if [ -n "$untracked_list" ]; then
      printf 'untracked:\n%s' "$untracked_list"
    fi
    printf '%s\n\n## Diff\n\n%sdiff\n' "$fence" "$fence"
    if [ -n "$diff_patch" ]; then
      head -n "$max_lines" "$diff_tmp"
      printf '\n... truncated at %s of %s lines; see %s\n' "$max_lines" "$diff_lines" "$diff_patch"
    else
      cat "$diff_tmp"
      if [ -s "$diff_tmp" ] && [ "$(tail -c 1 "$diff_tmp" | wc -l)" -eq 0 ]; then
        printf '\n'
      fi
    fi
    printf '%s\n' "$fence"
  fi
} >"$handover"

printf 'handover=%s\nfiles=%s\nscope=%s\nempty=%s\nchanged_files=%s\ndiff_lines=%s\nuntracked=%s\n' \
  "$handover" "$files_file" "$scope" "$empty" "$total_files" "$diff_lines" "$untracked_count"
if [ -n "$diff_patch" ]; then
  printf 'diff_patch=%s\n' "$diff_patch"
fi
