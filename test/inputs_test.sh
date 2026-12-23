#!/usr/bin/env bash
# Input validation and the Ruby check, which fail before anything is installed.

test_rejects_an_unknown_install_mode() {
  step::run install=brew

  assert::failure
  assert::contains "$STEP_OUTPUT" "install must be auto, bundler or gem, got 'brew'"
  [ ! -s "$TEST_ROOT/calls.log" ] || fail "nothing should be installed:\n$(calls)"
}

test_rejects_an_unknown_doctor_value() {
  step::run doctor=true

  assert::failure
  assert::contains "$STEP_OUTPUT" "doctor must be yes or no, got 'true'"
}

test_rejects_a_missing_working_dir() {
  step::run working_dir="$TEST_ROOT/missing"

  assert::failure
  assert::contains "$STEP_OUTPUT" "working_dir '$TEST_ROOT/missing' is not a folder"
}

test_fails_on_a_ruby_older_than_3_3() {
  step::run FAKE_RUBY_TOO_OLD=1

  assert::failure
  assert::contains "$STEP_OUTPUT" "Ruby 3.3 or later is needed, found 2.6.10"
  [ ! -s "$TEST_ROOT/calls.log" ] || fail "nothing should be installed:\n$(calls)"
}

test_fails_without_ruby() {
  rm "$TEST_ROOT/bin/ruby"
  # Only links to the tools the step needs: /bin and /usr/bin hold a system Ruby on macOS (2.6)
  # and on GitHub's Ubuntu runners (3.2), and on Ubuntu /bin is /usr/bin
  local tool
  for tool in bash env grep sed awk dirname cat; do
    ln -s "$(command -v "$tool")" "$TEST_ROOT/bin/$tool"
  done

  # step::run (test/support.sh) reads it
  # shellcheck disable=SC2034
  STEP_PATH="$TEST_ROOT/bin"
  step::run

  assert::failure
  assert::contains "$STEP_OUTPUT" "Ruby 3.3 or later is needed, and none was found"
}
