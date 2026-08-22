#!/bin/bash
set -e

cd "${GITHUB_WORKSPACE}/${PKG_PATH}"

echo "::group::Lint PKGBUILD"
namcap PKGBUILD
echo "::endgroup::"

echo "::group::Build package"
paru -Syu --noconfirm
chown -R builder .
su builder -c "paru -B . --noconfirm --skipreview --noprogressbar --removemake --mflags '--nocheck'"
echo "::endgroup::"

if [ "${GITHUB_EVENT_NAME}" = "push" ] && [ "${GITHUB_REF}" = "refs/heads/main" ]; then
  echo "::group::Create release"
  git config --global --add safe.directory "${GITHUB_WORKSPACE}"
  _ver=$(grep '^pkgver=' PKGBUILD | cut -d= -f2)
  _rel=$(grep '^pkgrel=' PKGBUILD | cut -d= -f2)
  gh release delete "${_ver}-${_rel}" --yes --cleanup-tag 2>/dev/null || true
  gh release create "${_ver}-${_rel}" --title "${_ver}-${_rel}" *.pkg.tar.zst
  echo "::endgroup::"
fi
