#!/usr/bin/env bash
# Builds against crmne/egui at upstream's own pin with patches/libraries/
# egui-text-clip.patch applied: a text field no longer clips glyphs taller
# than their row, such as Arabic dots and descenders in the enlarged Arabic
# face (emilk/egui#8812, as carried by crmne/egui#6 for crmne/zapfast#780).
# With patches/0022 the composer and the search fields show Arabic whole.
#
# Runs in the upstream checkout once the patches are applied. It fetches that
# one egui commit into .zapfastx/egui, applies the fix there, and points
# Cargo.toml's egui crates at it; their Cargo.lock entries only lose their git
# source, so every version stays and the --locked build that follows holds.
# Any pin works while the fix applies. When it does not, or upstream stops
# taking egui from crmne/egui, egui is left as upstream has it and a notice
# says so: refresh the fix, or remove this script once crmne/egui has it.
set -euo pipefail

fix="$(cd "$(dirname "$0")/../patches/libraries" && pwd)/egui-text-clip.patch"
notice() {
  echo "::notice title=egui left as upstream has it::$1, so text fields may clip Arabic marks again. Refresh patches/libraries/egui-text-clip.patch, or remove scripts/patch-egui.sh once crmne/egui has the fix."
}

rev=$(grep -oE 'git = "https://github.com/crmne/egui", rev = "[0-9a-f]{40}"' Cargo.toml |
  grep -oE '[0-9a-f]{40}' | sort -u)
if [ "$(printf '%s\n' "$rev" | grep -c .)" != 1 ]; then
  notice "Upstream does not take egui from one crmne/egui commit"
  exit 0
fi

dir=.zapfastx/egui
rm -rf "$dir"
mkdir -p "$dir"
git -C "$dir" init -q
git -C "$dir" fetch -q --depth 1 https://github.com/crmne/egui "$rev"
git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
if ! git -C "$dir" apply --check "$fix" 2>/dev/null; then
  rm -rf "$dir"
  notice "The fix no longer applies to crmne/egui ${rev:0:7}"
  exit 0
fi
git -C "$dir" apply "$fix"

# Every crate upstream takes from that commit, by its folder in egui's tree.
# Literal replacements by perl, as in repin-whatsapp-rust.sh.
REV=$rev DIR=$dir perl -pi -e \
  's{^(\w[\w-]*) = \{ git = "https://github.com/crmne/egui", rev = "\Q$ENV{REV}\E" \}}{$1 = { path = "$ENV{DIR}/crates/$1" }}' \
  Cargo.toml
SOURCE="source = \"git+https://github.com/crmne/egui?rev=$rev#$rev\"" perl -ni -e \
  'print unless $_ eq "$ENV{SOURCE}\n"' Cargo.lock
if grep -qF 'git = "https://github.com/crmne/egui"' Cargo.toml || grep -qF "crmne/egui?rev=$rev" Cargo.lock; then
  echo "::error title=egui pin::Cargo.toml or Cargo.lock still names crmne/egui"
  exit 1
fi
echo "egui now built from crmne/egui ${rev:0:7} plus the text field clip fix"
