# bitrise-step-secure-keys

[![CI](https://github.com/derian-cordoba/bitrise-step-secure-keys/actions/workflows/ci.yml/badge.svg)](https://github.com/derian-cordoba/bitrise-step-secure-keys/actions/workflows/ci.yml)

A [Bitrise](https://bitrise.io) Step for [secure-keys](https://github.com/derian-cordoba/secure-keys). secure-keys encrypts your app's secrets into a git-ignored Swift file from an Xcode build phase, reading them from the Keychain locally and from environment variables on CI.

Add it before the Step that builds the app. It:

1. Installs secure-keys, through Bundler when your `Gemfile.lock` lists it, and as a gem otherwise.
2. Exports `SECURE_KEYS_COMMAND`, so the build phase runs that copy, and `SECURE_KEYS_CI=true`.
3. Runs `secure-keys doctor`, which fails before the build with every missing secret at once, without printing values.

## Getting started

Your project needs the secure-keys build phase, added once with `secure-keys source install --target MyApp` and committed. Then:

1. In **Secrets**, add each secret by the name the build phase looks up: the exact name (`apiKey`), uppercased (`APIKEY`), or with a `SECURE_KEYS_` prefix. Mark them **Protected**, so they stay out of pull requests from forks.
2. Pin Ruby 3.3 or later with a `.ruby-version` or `.tool-versions` file. macOS's own Ruby is 2.6.
3. Add the Step to `bitrise.yml`, at a release tag:

```yaml
workflows:
  archive:
    steps:
      - git-clone@8: {}
      - git::https://github.com/derian-cordoba/bitrise-step-secure-keys.git@1.0.0:
          title: secure-keys
          inputs:
            - target: MyApp
      - xcode-archive@5:
          inputs:
            - project_path: MyApp.xcodeproj
            - scheme: MyApp
```

The archive Step's `xcodebuild` passes the Workflow's environment to the build phase, so it finds `SECURE_KEYS_COMMAND` and the secrets.

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `~> 3.0` | The gem version requirement, such as `3.5.0`. Ignored when secure-keys comes from your `Gemfile.lock`. |
| `install` | `auto` | `auto` uses Bundler when your `Gemfile.lock` lists secure-keys, and installs the gem otherwise. `bundler` or `gem` forces one. |
| `doctor` | `yes` | `no` skips `secure-keys doctor`. |
| `target` | | The app target doctor checks (`--target`). Needed when the project has several. |
| `environment` | | The environment in `.secure-keys.yml` that doctor checks (`--env`). |
| `working_dir` | `$BITRISE_SOURCE_DIR` | The folder with your `.xcodeproj` (and `Gemfile`, if you use one). |

## Outputs

| Output | Description |
|---|---|
| `SECURE_KEYS_COMMAND` | The command the build phase runs: `bundle exec secure-keys`, or the gem's absolute path. |
| `SECURE_KEYS_INSTALLED_VERSION` | The secure-keys version in use. |

The Step also exports `SECURE_KEYS_CI=true`, and `BUNDLE_GEMFILE` with Bundler, since the build phase runs from the project folder.

## Several environments

With environments in `.secure-keys.yml`, check the one the Workflow builds. Each one's `keys:` lists the names to read:

```yaml
- git::https://github.com/derian-cordoba/bitrise-step-secure-keys.git@1.0.0:
    inputs:
      - target: MyApp
      - environment: production
```

## Troubleshooting

- **`Ruby 3.3 or later is needed`.** Pin one with a `.ruby-version` or `.tool-versions` file in `working_dir`; the stack's version manager picks it up.
- **doctor lists a missing secret.** Add it in **Secrets**. Pull requests from forks don't get protected secrets.
- **The build phase uses another secure-keys.** Run this Step in the same Workflow as the build, before it.

More in the [secure-keys documentation](https://derian-cordoba.github.io/secure-keys/ci.html).

## Development

The Step is bash: `step.sh` reads the inputs and runs the parts in `lib/` (inputs, Ruby check, install, outputs, doctor).

```bash
bash test/run.sh        # unit tests, against fake ruby, gem, bundle and envman
bitrise run check       # unit tests, shellcheck, and the StepLib audit of step.yml
bitrise run e2e         # runs the Step for real, installing the published gem into _tmp
bitrise run ci          # both; what CI runs
```

## Releasing

1. Add a `CHANGELOG.md` section.
2. Tag the commit on `main` (`git tag 1.0.1 && git push origin 1.0.1`) and create a GitHub Release for it.

Tags are what `git::…@1.0.0` resolves, so never move one.

## License

MIT. See [LICENSE](LICENSE).
