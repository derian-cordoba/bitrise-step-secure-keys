#!/usr/bin/env bash
# Runs the step's tests: test/support.sh provides the sandbox, test/*_test.sh the cases.
# Every function named test_* in those files is a test.
set -eo pipefail

STEP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export STEP_DIR

# shellcheck source=test/support.sh
source "${STEP_DIR}/test/support.sh"

for file in "${STEP_DIR}"/test/*_test.sh; do
  # shellcheck source=/dev/null
  source "$file"
done

echo "secure-keys step tests"
for name in $(declare -F | awk '{ print $3 }' | grep '^test_'); do
  test::run "$name"
done

echo "${PASSES} passed, ${FAILURES} failed"
[ "$FAILURES" -eq 0 ]
