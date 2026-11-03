# Homebrew tap for Pangolin CLI

This tap installs the official [Pangolin CLI](https://github.com/fosrl/cli)
binary on Linux. It is separate from the macOS `pangolin` cask, which installs
the Pangolin desktop application.

## Install

After publishing this directory as a GitHub repository named
`homebrew-pangolin-cli`:

```sh
brew tap YOUR_GITHUB_USER/pangolin-cli
brew install pangolin-cli
```

Or install directly from a checked-out copy:

```sh
brew install --formula ./Formula/pangolin-cli.rb
```

The installed command is `pangolin`:

```sh
pangolin login
pangolin up
```

Pangolin needs access to Linux networking facilities to create its tunnel.
Homebrew installs it as a normal host binary, so it is not subject to Flatpak
sandboxing. Run `pangolin up` normally first; follow any privilege instructions
printed by Pangolin itself rather than running the whole Homebrew installation
as root.

## Supported platforms

- Linux x86_64 (Intel/AMD)
- Linux ARM64 (AArch64)

## Updating

When Pangolin publishes a new release, update `version`, both download URLs,
and their SHA-256 values in `Formula/pangolin-cli.rb`, then run:

```sh
brew audit --strict --online pangolin-cli
brew test pangolin-cli
```

The release API exposes a SHA-256 digest for each asset:

```sh
curl -fsSL https://api.github.com/repos/fosrl/cli/releases/latest
```

## Automatic updates with Gitea Actions

The workflow in `.gitea/workflows/update-pangolin-cli.yml` checks upstream every
six hours and can also be run manually. When a new stable release appears, it:

1. Downloads the x86_64 and ARM64 release binaries.
2. Verifies each download against the SHA-256 digest published by GitHub.
3. Executes the native binary and checks its reported version.
4. Updates and tests the Homebrew formula in Homebrew's official Linux image.
5. Commits and pushes the update back to the default branch.

Enable Actions for the Gitea repository and attach a runner with the
`ubuntu-latest` label. The job requests `contents: write`; the repository's
Actions token policy must permit that access. No personal access token is
needed when the built-in `GITEA_TOKEN` is allowed to write repository content.
