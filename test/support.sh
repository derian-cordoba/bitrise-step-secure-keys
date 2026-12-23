#!/usr/bin/env bash
# Test helpers: a sandbox with fake ruby, gem, bundle, envman and secure-keys that record their calls,
# and a few assertions. Nothing touches the network or the real Ruby.
# The fakes' bodies are single-quoted on purpose: they expand when the fake runs, not here.
# shellcheck disable=SC2016

TEST_ROOT=""
FAILURES=0
PASSES=0

# Creates a fresh sandbox: $TEST_ROOT/bin (fakes), $TEST_ROOT/project, $TEST_ROOT/calls.log, $TEST_ROOT/envman.log
sandbox::create() {
  # Through `pwd`, so the path matches what the step sees (TMPDIR often ends with a slash)
  TEST_ROOT="$(cd "$(mktemp -d "${TMPDIR:-/tmp}/secure-keys-step.XXXXXX")" && pwd)"
  STEP_PATH="$TEST_ROOT/bin:/usr/bin:/bin"
  mkdir -p "$TEST_ROOT/bin" "$TEST_ROOT/project"
  : > "$TEST_ROOT/calls.log"
  : > "$TEST_ROOT/envman.log"

  sandbox::fake ruby '
case "$*" in
  *RUBY_VERSION*">="*) exit "${FAKE_RUBY_TOO_OLD:-0}" ;;
  *RUBY_VERSION*) printf "2.6.10" ;;
  *find_by_name*) printf "3.5.0" ;;
  *Gem.bindir*) printf "%s" "$FAKE_BIN" ;;
esac'
  sandbox::fake gem 'echo "gem $*" >> "$CALLS"'
  sandbox::fake bundle '
echo "bundle $* (gemfile=$BUNDLE_GEMFILE)" >> "$CALLS"
case "$*" in
  "exec secure-keys --version") echo "secure-keys version: v3.5.0" ;;
  "exec secure-keys doctor"*) exit "${FAKE_DOCTOR_STATUS:-0}" ;;
esac'
  sandbox::fake secure-keys 'echo "secure-keys $* (pwd=$PWD, ci=$SECURE_KEYS_CI)" >> "$CALLS"; exit "${FAKE_DOCTOR_STATUS:-0}"'
  # envman add --key NAME --value VALUE
  sandbox::fake envman 'echo "$3=$5" >> "$ENVMAN_LOG"'
}

sandbox::fake() {
  printf '#!/bin/bash\n%s\n' "$2" > "$TEST_ROOT/bin/$1"
  chmod +x "$TEST_ROOT/bin/$1"
}

sandbox::destroy() {
  rm -rf "$TEST_ROOT"
}

# Runs step.sh in the sandbox with a clean environment plus the given NAME=value pairs, and STEP_PATH as PATH.
# Sets STEP_STATUS, STEP_OUTPUT (stdout and stderr).
step::run() {
  set +e
  STEP_OUTPUT="$(
    env -i \
      PATH="$STEP_PATH" \
      HOME="$TEST_ROOT" \
      CALLS="$TEST_ROOT/calls.log" \
      ENVMAN_LOG="$TEST_ROOT/envman.log" \
      FAKE_BIN="$TEST_ROOT/bin" \
      working_dir="$TEST_ROOT/project" \
      "$@" \
      /bin/bash "$STEP_DIR/step.sh" 2>&1
  )"
  STEP_STATUS=$?
  set -e
}

calls() { cat "$TEST_ROOT/calls.log"; }
exports() { cat "$TEST_ROOT/envman.log"; }

# MARK: assertions

assert::success() {
  [ "$STEP_STATUS" -eq 0 ] || fail "expected success, got ${STEP_STATUS}:\n${STEP_OUTPUT}"
}

assert::failure() {
  [ "$STEP_STATUS" -ne 0 ] || fail "expected a failure, the step succeeded:\n${STEP_OUTPUT}"
}

# @param $1 the text, $2 the expected line or substring, $3 a label
assert::contains() {
  case "$1" in
    *"$2"*) ;;
    *) fail "expected ${3:-output} to contain '$2', got:\n$1" ;;
  esac
}

assert::not_contains() {
  case "$1" in
    *"$2"*) fail "expected ${3:-output} not to contain '$2', got:\n$1" ;;
  esac
}

# Records the failure in the sandbox: `set -e` is ignored inside a function called from an `if`,
# so a failed assertion can't rely on stopping the test
fail() {
  printf '%b\n' "$*" >&2
  touch "$TEST_ROOT/failed"
  return 1
}

# Runs one test function in its own sandbox and records the result
test::run() {
  local name="$1"
  sandbox::create
  ( "$name" ) || touch "$TEST_ROOT/failed"
  if [ ! -e "$TEST_ROOT/failed" ]; then
    PASSES=$((PASSES + 1))
    printf '  \e[32m✓\e[0m %s\n' "$name"
  else
    FAILURES=$((FAILURES + 1))
    printf '  \e[31m✗\e[0m %s\n' "$name"
  fi
  sandbox::destroy
}
