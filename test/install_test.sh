#!/usr/bin/env bash
# How the step installs secure-keys and what it exports.

test_gem_mode_installs_the_gem_and_exports_its_wrapper() {
  step::run doctor=no

  assert::success
  assert::contains "$(calls)" "gem install secure-keys --version ~> 3.0 --no-document" calls
  assert::contains "$(exports)" "SECURE_KEYS_COMMAND=$TEST_ROOT/bin/secure-keys" exports
  assert::contains "$(exports)" "SECURE_KEYS_INSTALLED_VERSION=3.5.0" exports
  assert::contains "$(exports)" "SECURE_KEYS_CI=true" exports
  assert::not_contains "$(exports)" "BUNDLE_GEMFILE=" exports
}

test_gem_mode_installs_the_requested_version() {
  step::run doctor=no version=3.5.0

  assert::success
  assert::contains "$(calls)" "gem install secure-keys --version 3.5.0 --no-document" calls
}

test_auto_uses_bundler_when_the_lockfile_lists_secure_keys() {
  printf 'GEM\n  specs:\n    secure-keys (3.5.0)\n' > "$TEST_ROOT/project/Gemfile.lock"

  step::run target=MyApp environment=production

  assert::success
  assert::contains "$(exports)" "SECURE_KEYS_COMMAND=bundle exec secure-keys" exports
  assert::contains "$(exports)" "BUNDLE_GEMFILE=$TEST_ROOT/project/Gemfile" exports
  assert::contains "$(calls)" "bundle exec secure-keys doctor --target MyApp --env production (gemfile=$TEST_ROOT/project/Gemfile)" calls
  assert::not_contains "$(calls)" "gem install" calls
}

test_auto_installs_the_gem_when_the_lockfile_does_not_list_it() {
  printf 'GEM\n  specs:\n    fastlane (2.228.0)\n' > "$TEST_ROOT/project/Gemfile.lock"

  step::run doctor=no

  assert::success
  assert::contains "$(calls)" "gem install secure-keys" calls
}

test_bundler_mode_needs_a_lockfile() {
  step::run install=bundler

  assert::failure
  assert::contains "$STEP_OUTPUT" "install: bundler needs $TEST_ROOT/project/Gemfile.lock"
}
