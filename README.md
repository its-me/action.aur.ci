# AUR CI

Custom Action for continuous integration of AUR packages.

## Purpose

Runs on every push and pull request against an AUR package repository. It lints the `PKGBUILD` with `namcap`, builds the package, and — on pushes to `main` — publishes a GitHub release with the built package artifact.

## Usage

```yaml
- uses: its-me/action.aur.ci@v0
  with:
    path: release
    github-token: ${{ secrets.GITHUB_TOKEN }}
```

`path` defaults to `.` and only needs to be set when the `PKGBUILD` lives in a subdirectory, e.g. a repo hosting more than one package.

## License

[MIT](LICENSE)
