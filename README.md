# AUR package CI

Custom Action for continuous integration of AUR packages.

## Purpose

Runs on every push and pull request against an AUR package repository. It lints the `PKGBUILD` with `namcap`, builds the package, and — when running on the `main` branch — publishes a GitHub release with the built package artifacts.

## How it works

1. **Lint** — runs `namcap PKGBUILD`. Warnings are printed but don't fail the run.
2. **Build** — upgrades the container's system (`paru -Syu`), then builds the package with `paru -B` as the unprivileged `builder` user, since `makepkg` refuses to run as root. Build dependencies, including AUR ones, are installed automatically and removed again afterward (`--removemake`). `check()` is skipped (`--nocheck`).
3. **Release** (only when `GITHUB_REF_NAME` is `main`, whatever the trigger) — creates a GitHub release tagged `<pkgver>-<pkgrel>` with every built `*.pkg.tar.zst` attached. If a release with that tag already exists, it is deleted together with its tag and recreated, so rebuilding the same version replaces the artifacts.

The action runs in a Docker container based on [`ghcr.io/its-me/archlinux:builder`](https://github.com/its-me/image.archlinux), so it needs a Linux runner (e.g. `ubuntu-latest`).

## Usage

```yaml
on:
  push:
  pull_request:

jobs:
  ci:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - uses: actions/checkout@v7

      - uses: its-me/action.aur.ci@v0
        with:
          path: release
```

## Inputs

| Input | Required | Default | Description |
|---|---|---|---|
| `path` | no | `.` | Directory containing the `PKGBUILD` to build, relative to the repository root. Only needs to be set when the `PKGBUILD` lives in a subdirectory, e.g. a repo hosting more than one package. |
| `github-token` | no | `${{ github.token }}` | Token used by `gh` to create the GitHub release. It needs `contents: write`. |

## Outputs

None.

## Permissions

On `main`, the job needs `contents: write` to create the release. On other branches and in pull requests, `contents: read` is enough.

## License

[MIT](LICENSE)
