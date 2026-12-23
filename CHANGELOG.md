# Changelog

## 1.0.0

- First release. Installs [secure-keys](https://github.com/derian-cordoba/secure-keys) through Bundler when your `Gemfile.lock` lists it, and as a gem otherwise; exports `SECURE_KEYS_COMMAND` (the command the Xcode build phase runs), `SECURE_KEYS_INSTALLED_VERSION`, `SECURE_KEYS_CI=true` and, with Bundler, `BUNDLE_GEMFILE`; and runs `secure-keys doctor` before the build. Inputs: `version`, `install`, `doctor`, `target`, `environment`, `working_dir`.
