#!/usr/bin/env bash
# Reads and validates the step inputs (step.yml), which Bitrise passes as environment variables.
# They are copied to SK_* names so the rest of the step doesn't depend on Bitrise's naming.

inputs::read() {
  SK_VERSION="${version:-~> 3.0}"
  SK_INSTALL="${install:-auto}"
  SK_DOCTOR="${doctor:-yes}"
  SK_TARGET="${target:-}"
  SK_ENVIRONMENT="${environment:-}"
  SK_WORKING_DIR="${working_dir:-.}"

  case "$SK_INSTALL" in
    auto | bundler | gem) ;;
    *) log::fail "install must be auto, bundler or gem, got '${SK_INSTALL}'" ;;
  esac

  case "$SK_DOCTOR" in
    yes | no) ;;
    *) log::fail "doctor must be yes or no, got '${SK_DOCTOR}'" ;;
  esac

  if [ ! -d "$SK_WORKING_DIR" ]; then
    log::fail "working_dir '${SK_WORKING_DIR}' is not a folder"
  fi

  log::info "secure-keys: install=${SK_INSTALL}, version=${SK_VERSION}, doctor=${SK_DOCTOR}, working_dir=${SK_WORKING_DIR}"
}
