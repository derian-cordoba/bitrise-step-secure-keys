#!/usr/bin/env bash
# Installs secure-keys, exports SECURE_KEYS_COMMAND for the build phase, and runs doctor.
# Each part lives in lib/; this file only reads the inputs and runs them in order.
set -eo pipefail

STEP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib/log.sh
source "${STEP_DIR}/lib/log.sh"
# shellcheck source=lib/inputs.sh
source "${STEP_DIR}/lib/inputs.sh"
# shellcheck source=lib/ruby.sh
source "${STEP_DIR}/lib/ruby.sh"
# shellcheck source=lib/install.sh
source "${STEP_DIR}/lib/install.sh"
# shellcheck source=lib/outputs.sh
source "${STEP_DIR}/lib/outputs.sh"
# shellcheck source=lib/doctor.sh
source "${STEP_DIR}/lib/doctor.sh"

main() {
  inputs::read
  cd "$SK_WORKING_DIR"

  ruby::require_minimum "3.3"
  install::resolve_mode
  install::run
  outputs::export
  doctor::run
}

main "$@"
