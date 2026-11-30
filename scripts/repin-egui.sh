#!/usr/bin/env bash
# Moves egui to Goodly58/egui: upstream's pin, crmne/egui, plus one commit
# that keeps a text field from clipping glyphs taller than their row, such as
# Arabic dots and descenders in the enlarged Arabic face (emilk/egui#8812, as
# carried by crmne/egui#6 for crmne/zapfast#780). With patches/0022 the
# composer and the search fields show Arabic whole.
#
# Runs in the upstream checkout once the patches are applied. Only a pin this
# script knows is replaced, each by the same pin plus that commit; the commit
# changes no manifest, so Cargo.lock keeps every version and only egui's
# sources move, and the --locked build that follows still holds. When
# upstream pins another egui this does nothing and says so: put the commit on
# the new pin in Goodly58/egui and add it below, or remove this script once
# crmne/egui has the fix.
set -euo pipefail

# upstream pin -> Goodly58/egui commit (the pin plus the fix)
pins="
06da5ee2b57c16d5b2fb5240c7b22aaf305e1cfa b871f5b4c48123336e28c3a6dbf68d46983df7aa
62561cc7cda5c6e81142de95b89be02149fc74fa b0e316cb16b26bbfb2698a6a43e44a9bc947366b
"

while read -r old_rev new_rev; do
  [ -n "$old_rev" ] || continue
  old_dep="git = \"https://github.com/crmne/egui\", rev = \"$old_rev\""
  grep -qF "$old_dep" Cargo.toml || continue
  new_dep="git = \"https://github.com/Goodly58/egui\", rev = \"$new_rev\""
  old_source="git+https://github.com/crmne/egui?rev=$old_rev#$old_rev"
  new_source="git+https://github.com/Goodly58/egui?rev=$new_rev#$new_rev"
  # Literal replacements by perl, as in repin-whatsapp-rust.sh.
  OLD=$old_dep NEW=$new_dep perl -pi.bak -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' Cargo.toml
  OLD=$old_source NEW=$new_source perl -pi.bak -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' Cargo.lock
  rm -f Cargo.toml.bak Cargo.lock.bak
  if grep -qF "crmne/egui?rev=$old_rev" Cargo.lock || ! grep -qF "$new_source" Cargo.lock; then
    echo "::error title=egui pin::Cargo.lock still names the old egui source"
    exit 1
  fi
  echo "egui now at Goodly58/egui ${new_rev:0:7} (crmne/egui ${old_rev:0:7} plus the text field clip fix)"
  exit 0
done <<< "$pins"

echo "::notice title=egui pin changed::Upstream pins an egui scripts/repin-egui.sh does not know, so it left it alone and text fields may clip Arabic marks again. Put the clip fix on the new pin in Goodly58/egui and add it to the script, or remove the script once crmne/egui has it."
