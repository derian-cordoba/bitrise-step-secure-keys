#!/usr/bin/env bash
# Checks the Ruby that the working directory selects (.ruby-version or .tool-versions, through the stack's
# version manager). secure-keys needs Ruby 3.3 or later; macOS's own Ruby is 2.6.

# @param $1 the minimum version, such as 3.3
ruby::require_minimum() {
  local minimum="$1"

  if ! command -v ruby > /dev/null 2>&1; then
    log::fail "Ruby ${minimum} or later is needed, and none was found. Add a .ruby-version or .tool-versions file, or a Step that installs Ruby, before this one."
  fi

  if ! ruby -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new(ARGV[0]))' "$minimum"; then
    log::fail "Ruby ${minimum} or later is needed, found $(ruby -e 'print RUBY_VERSION'). Pin one with a .ruby-version or .tool-versions file in working_dir."
  fi
}
