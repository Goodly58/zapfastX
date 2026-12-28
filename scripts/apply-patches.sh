#!/usr/bin/env bash
# Applies the patches in $1, in order, to the upstream checkout in the current
# directory. One at a time, since later patches build on earlier ones. A patch
# whose change upstream already has (it reverses cleanly) is skipped with a
# warning, so a change upstream adopts doesn't stop the build; a patch that
# neither applies nor reverses fails, showing why.
#
# When upstream's newer code has moved past a patch, patches/next holds its
# version for that code under the same name; an empty one there means the
# newer code already does what the patch did, and one that is only there is
# made for that code alone. patches/RELEASE names the ZapFast release the
# patches themselves are made for. On that release a next version is tried only
# when the patch neither applies nor reverses, and one that is only in next
# waits; on any other version next is tried first, since a patch can still
# apply there and no longer build. Once upstream releases that code, the next
# versions replace the patches, RELEASE moves on, and patches/next empties
# again.
#
# Then the optional patches in $1/optional: looks rather than fixes, which a
# release can go without. Their versions for newer code are in
# $1/next/optional. One that no longer applies is skipped with a warning
# instead of stopping the build, and the ones applied are listed in
# .zapfastx-optional, so scripts/drop-optional.sh can take them out again if
# the build fails with them.
set -euo pipefail

version=$(sed -n 's/^version = "\(.*\)"$/\1/p' Cargo.toml | head -n 1)
newer=false
if [ "$version" != "$(cat "$1/RELEASE")" ]; then
  newer=true
  echo "ZapFast $version is not $(cat "$1/RELEASE"), so patches/next is tried first"
fi

names=$(for patch in "$1"/*.patch "$1"/next/*.patch; do
  [ ! -e "$patch" ] || basename "$patch"
done | sort -u)

for name in $names; do
  patch="$1/$name"
  next="$1/next/$name"
  if [ ! -e "$patch" ]; then
    if ! $newer; then
      echo "$name: made for newer code than this release, so it waits"
      continue
    fi
    patch="$next"
  fi
  if $newer && [ -e "$next" ] && [ ! -s "$next" ]; then
    echo "$name: upstream's newer code already does this, so it is skipped"
  elif $newer && [ -s "$next" ] && git apply --check "$next" 2>/dev/null; then
    echo "$name: applying its version for upstream's newer code, from patches/next"
    git apply --verbose "$next"
  elif git apply --check "$patch" 2>/dev/null; then
    git apply --verbose "$patch"
  elif git apply --reverse --check "$patch" 2>/dev/null; then
    echo "::warning title=Patch already upstream::$name is already in upstream and can be removed from patches/"
  elif [ -e "$next" ] && [ ! -s "$next" ]; then
    echo "$name: upstream's newer code already does this, so it is skipped"
  elif [ -s "$next" ] && git apply --check "$next" 2>/dev/null; then
    echo "$name: applying its version for upstream's newer code, from patches/next"
    git apply --verbose "$next"
  else
    git apply --verbose "$patch"
  fi
done

: > .zapfastx-optional
for patch in "$1"/optional/*.patch; do
  [ -e "$patch" ] || continue
  name=$(basename "$patch")
  next="$1/next/optional/$name"
  if $newer && [ -s "$next" ] && git apply --check "$next" 2>/dev/null; then
    patch="$next"
  fi
  if git apply --check "$patch" 2>/dev/null; then
    git apply --verbose "$patch"
    realpath "$patch" >> .zapfastx-optional
  else
    echo "::warning title=Optional patch skipped::$name no longer applies to this upstream release, so this build goes without it until patches/optional is updated"
  fi
done
