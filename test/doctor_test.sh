#!/usr/bin/env bash
# secure-keys doctor, which runs before the build.

test_doctor_runs_in_the_working_dir_by_default() {
  step::run

  assert::success
  assert::contains "$(calls)" "secure-keys doctor (pwd=$TEST_ROOT/project, ci=true)" calls
}

test_doctor_no_skips_it() {
  step::run doctor=no

  assert::success
  assert::not_contains "$(calls)" "doctor" calls
  assert::contains "$STEP_OUTPUT" "Skipping secure-keys doctor"
}

test_a_failed_doctor_fails_the_step() {
  step::run FAKE_DOCTOR_STATUS=1

  assert::failure
}
