#!/usr/bin/env bash
# Runs `secure-keys doctor` before the build: it fails with every missing secret at once, and never prints values.

doctor::run() {
  if [ "$SK_DOCTOR" != yes ]; then
    log::info "Skipping secure-keys doctor (doctor: no)"
    return 0
  fi

  local args=(doctor)
  if [ -n "$SK_TARGET" ]; then args+=(--target "$SK_TARGET"); fi
  if [ -n "$SK_ENVIRONMENT" ]; then args+=(--env "$SK_ENVIRONMENT"); fi

  # SK_COMMAND is "bundle exec secure-keys" or a path, never user input, so word splitting is wanted
  # shellcheck disable=SC2086
  SECURE_KEYS_CI=true $SK_COMMAND "${args[@]}"
}
