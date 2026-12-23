#!/usr/bin/env bash
# Exports the results to the following Steps with envman. xcodebuild passes the environment to the build
# phase, which runs SECURE_KEYS_COMMAND and reads the secrets from environment variables (SECURE_KEYS_CI).

outputs::export() {
  envman add --key SECURE_KEYS_COMMAND --value "$SK_COMMAND"
  envman add --key SECURE_KEYS_INSTALLED_VERSION --value "$SK_INSTALLED_VERSION"
  envman add --key SECURE_KEYS_CI --value "true"

  # The build phase runs from $SRCROOT, so it needs the Gemfile by name
  if [ "$SK_MODE" = bundler ]; then
    envman add --key BUNDLE_GEMFILE --value "$SK_GEMFILE"
  fi
}
