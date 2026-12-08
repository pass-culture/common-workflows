#!/usr/bin/env bash
# Check pass Culture workflow filename and name conventions.
# https://github.com/pass-culture/pass-culture-main/blob/master/.github/CONTRIBUTING.md
set -euo pipefail

workflows_dir="${1:-.github/workflows}"
name_re='^[0-9] \[(CI|CD|Docker|Slack|test|on_workflow)(/[A-Za-z0-9_-]+)?\] [^[:space:]]'
fail=0

shopt -s nullglob
files=("$workflows_dir"/*.yml "$workflows_dir"/*.yaml)
if [ "${#files[@]}" -eq 0 ]; then
  echo "No workflow files in $workflows_dir"
  exit 0
fi

workflow_name() {
  local raw
  raw=$(grep -E '^name:' "$1" | head -1 || true)
  raw=${raw#name:}
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  if [[ "$raw" == \"*\" && "$raw" == *\" ]]; then
    raw=${raw#\"}
    raw=${raw%\"}
  elif [[ "$raw" == \'*\' && "$raw" == *\' ]]; then
    raw=${raw#\'}
    raw=${raw%\'}
  fi
  printf '%s' "$raw"
}

has_workflow_call() {
  awk '
    /^on:/ { in_on = 1 }
    in_on && /^[^ #[:space:]]/ && !/^on:/ { exit }
    in_on { print }
  ' "$1" | grep -q 'workflow_call'
}

for file in "${files[@]}"; do
  base=$(basename "$file")

  case "$base" in
    ci_* | cd_* | docker_* | slack_* | test_*) ;;
    *)
      echo "::error file=$file::Workflow filename must start with ci_, cd_, docker_, slack_ or test_"
      fail=1
      ;;
  esac

  if has_workflow_call "$file"; then
    case "$base" in
      docker_* | slack_* | *_sub_*) ;;
      *)
        echo "::error file=$file::A workflow with workflow_call must be named ci_sub_*, cd_sub_*, docker_* or slack_*"
        fail=1
        ;;
    esac
  fi

  name=$(workflow_name "$file")
  if ! [[ "$name" =~ $name_re ]]; then
    echo "::error file=$file::Workflow name must match '<digit> [CI|CD|Docker|Slack|test|on_workflow] <text>', got: ${name:-<missing>}"
    fail=1
  fi
done

exit "$fail"
