# Trellis Desktop and MLXL3 CLI for Homebrew

Install [Trellis Desktop](https://github.com/0xZKnw/trellis) or the standalone MLXL3 engine on Apple Silicon.

## Install

Requires Apple Silicon and macOS 26.2 or later.

```bash
# Desktop app (bundles its own engine)
brew install --cask 0xzknw/mlxl3/mlxl3-desktop

# Command-line engine only: mlxl3 run / serve / hub …
brew install 0xzknw/mlxl3/mlxl3
```

Use the fully qualified names above: Homebrew 7 refuses to load formulae and
casks from a third-party tap until they are trusted, and installing by full
name trusts that item. After `brew tap 0xzknw/mlxl3` alone, run
`brew trust 0xzknw/mlxl3` before `brew install mlxl3`.

The Desktop app is ad-hoc signed, not notarized: on first launch macOS may ask
for approval in System Settings → Privacy & Security → Open Anyway. The app
updates itself (`auto_updates true`), so `brew upgrade` skips it unless
`--greedy` is passed. The `mlxl3` formula is upgraded by `brew upgrade`.

## Moving from MLXL3 Desktop

After the GitHub rename, installed MLXL3 2 and Trellis 3 previews may stop offering updates. Once version 3 appears in the cask, quit Desktop, back up your workspace and run `brew update` followed by `brew upgrade --cask --greedy 0xzknw/mlxl3/mlxl3-desktop`. The tap and command names stay the same. See the [migration guide](https://github.com/0xZKnw/trellis/blob/main/docs/desktop/trellis-v3.md) for manual installations.

## Contents

| Path | Source release | Version |
|---|---|---|
| `Casks/mlxl3-desktop.rb` | `v*` tags, `MLXL3-Desktop-v<version>-b<build>-Apple-Silicon.dmg` | `<version>,<build>` |
| `Formula/mlxl3.rb` | `engine-v*` tags, `MLXL3-Engine-v<version>-arm64.tar.gz` | `<version>` |

The formula installs the five archive files together in `libexec` (the
executable loads `@rpath/libmlx.dylib` from its own folder, and MLX finds
`mlx.metallib` beside `libmlx.dylib`) and puts a small `mlxl3` launcher in
`bin`. Registered models live in `~/.config/mlxl3` (`MLXL3_HOME`).

## Updates

`.github/workflows/bump.yml` runs as soon as a stable MLXL3 release is
published (started by `homebrew-tap.yml` in the main repository), every three
hours as a fallback, and on demand. It runs
`brew livecheck` on the tap, rewrites the version and SHA-256 of each outdated
item with `brew bump-*-pr --write-only` (Homebrew downloads the new artifact to
compute the checksum), commits one change per item, runs `brew style` and
`brew audit --strict`, then pushes to `main`. A failed livecheck stops the run
instead of reporting "nothing to bump".

`.github/workflows/tests.yml` audits every push and pull request, then installs
and tests the formula and the cask on a `macos-26` runner.

The cask's livecheck reads the latest GitHub release, which is always a Desktop
release because engine releases are published with `--latest=false`. Beta
(prerelease) Desktop builds are not covered.

## Official Homebrew repositories

Not eligible yet:

- **homebrew/cask** requires a Developer ID signature and Apple notarization
  (Gatekeeper must accept the app) and a notable project (for a submission by
  the author: at least 75 stars, or 30 forks or watchers).
- **homebrew/core** builds every formula from source on Homebrew's CI, without
  prebuilt binaries, and has the same notability bar.
