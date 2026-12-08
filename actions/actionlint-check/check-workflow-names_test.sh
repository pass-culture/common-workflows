#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd)
checker="$script_dir/check-workflow-names.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

pass_dir="$root/pass"
fail_dir="$root/fail"
mkdir -p "$pass_dir" "$fail_dir"

cat >"$pass_dir/ci_check_pr.yml" <<'EOF'
name: 1 [CI] PR checks
on:
  pull_request:
EOF

cat >"$pass_dir/ci_sub_test_changes.yml" <<'EOF'
name: "3 [CI] Test changes"
on:
  workflow_call:
EOF

cat >"$pass_dir/cd_sub_deploy_app.yml" <<'EOF'
name: 3 [CD] Deploy app
on:
  workflow_dispatch:
  workflow_call:
EOF

cat >"$pass_dir/docker_build_image.yml" <<'EOF'
name: 4 [Docker] Build image
on: workflow_call
EOF

cat >"$pass_dir/slack_post_message_workflow.yml" <<'EOF'
name: 4 [Slack] Post message
on:
  workflow_call:
EOF

cat >"$pass_dir/test_deploy.yml" <<'EOF'
name: "9 [test] deploy ops"
on:
  workflow_dispatch:
EOF

cat >"$pass_dir/ci_daily_security_scan.yml" <<'EOF'
name: 3 [CI] Daily Security scan
on:
  schedule:
    - cron: '0 0 * * *'
EOF

cat >"$fail_dir/dev_on_workflow_check_folder_changes.yml" <<'EOF'
name: "3 [on_workflow] Check folder changes"
on:
  workflow_call:
EOF

cat >"$fail_dir/ci_called_directly.yml" <<'EOF'
name: 3 [CI] Called directly
on:
  workflow_call:
EOF

cat >"$fail_dir/ci_check_pr.yml" <<'EOF'
name: Semgrep
on:
  pull_request:
EOF

bash "$checker" "$pass_dir" >/dev/null

set +e
output=$(bash "$checker" "$fail_dir" 2>&1)
status=$?
set -e

test "$status" -ne 0
echo "$output" | grep -q 'dev_on_workflow_check_folder_changes.yml'
echo "$output" | grep -q 'ci_called_directly.yml'
echo "$output" | grep -q 'Semgrep'

echo "ok"
