#!/usr/bin/env bash
# Installs secure-keys through Bundler or as a gem, and sets:
#   SK_MODE     bundler or gem
#   SK_GEMFILE  the Gemfile Bundler uses (bundler mode)
#   SK_COMMAND  the command the build phase runs
#   SK_INSTALLED_VERSION

# Chooses bundler when the Gemfile.lock lists secure-keys (auto), or checks the forced mode
install::resolve_mode() {
  SK_GEMFILE="${BUNDLE_GEMFILE:-$PWD/Gemfile}"

  case "$SK_INSTALL" in
    auto)
      if [ -f "${SK_GEMFILE}.lock" ] && grep -Eq '^    secure-keys \(' "${SK_GEMFILE}.lock"; then
        SK_MODE=bundler
      else
        SK_MODE=gem
      fi
      ;;
    bundler)
      if [ ! -f "${SK_GEMFILE}.lock" ]; then
        log::fail "install: bundler needs ${SK_GEMFILE}.lock"
      fi
      SK_MODE=bundler
      ;;
    gem) SK_MODE=gem ;;
  esac
}

install::run() {
  if [ "$SK_MODE" = bundler ]; then
    install::with_bundler
  else
    install::with_gem
  fi

  log::success "secure-keys ${SK_INSTALLED_VERSION} (${SK_MODE}): the build phase runs '${SK_COMMAND}'"
}

install::with_bundler() {
  BUNDLE_GEMFILE="$SK_GEMFILE" bundle check > /dev/null || BUNDLE_GEMFILE="$SK_GEMFILE" bundle install
  export BUNDLE_GEMFILE="$SK_GEMFILE"

  SK_COMMAND="bundle exec secure-keys"
  SK_INSTALLED_VERSION="$(bundle exec secure-keys --version | sed 's/^.* v//')"
}

install::with_gem() {
  gem install secure-keys --version "$SK_VERSION" --no-document

  SK_INSTALLED_VERSION="$(ruby -e 'print Gem::Specification.find_by_name("secure-keys", ARGV[0]).version' "$SK_VERSION")"
  # RubyGems' wrapper, by absolute path: its shebang names this Ruby, so the build phase doesn't depend on PATH
  SK_COMMAND="$(ruby -e 'print Gem.bindir')/secure-keys"
}
