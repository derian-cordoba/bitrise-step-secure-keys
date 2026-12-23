#!/usr/bin/env bash
# Logging helpers. Messages never include a secret value: the step only handles names and commands.

log::info() {
  echo "$*"
}

log::success() {
  printf '\e[32m%s\e[0m\n' "$*"
}

# Prints an error and exits; the step fails with it
log::fail() {
  printf '\e[31m%s\e[0m\n' "$*" >&2
  exit 1
}
