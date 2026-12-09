#!/usr/bin/env bash
# Moves whatsapp-rust to a Goodly58/whatsapp-rust commit: upstream's pin of
# oxidezap/whatsapp-rust plus a commit of ours that asks for a group's
# unverified members in one request. Before a device's first send to a group,
# the library checks each member's primary identity key. Upstream asked one
# member at a time, about three a second, and since #2077 eight at a time, so
# a group of a thousand can hold a message on the clock for minutes; ours asks
# for all of them at once.
#
# Each pin upstream uses has its own commit of ours:
#   719f294 (ZapFast 0.21) -> 6c6d494, branch zapfast-group-send: plus #2077
#                             (6964809), which that pin predates, and ours
#   051f90a (main, Dec 7) -> 6ceb3b5, branch zapfast-group-send-051f90a: ours
#   8d17998 (ZapFast 0.22) -> 0bc631b, branch zapfast-group-send-8d17998: ours
#                             reworked for #2234 and #2239, which look a cold
#                             primary up by its bundle, then by the identity
#                             query when the server refuses that; ours does
#                             both steps for the whole group at once
#
# Runs in the upstream checkout once the patches are applied. Only those exact
# pins are replaced. The fork commits change no manifest, so Cargo.lock keeps
# every version and only its whatsapp-rust sources move, and the --locked
# build that follows still holds. When upstream pins another commit this does
# nothing and says so: rebase ours onto the new pin and add it here, or remove
# this script once upstream asks for a group's members in one request.
set -euo pipefail

old_rev=$(grep -oE 'whatsapp-rust = \{ git = "https://github.com/oxidezap/whatsapp-rust", rev = "[0-9a-f]{40}"' Cargo.toml |
  grep -oE '[0-9a-f]{40}' || true)
case "$old_rev" in
  719f29498124acaede51c555c8f1c7a1c423fb3d) new_rev=6c6d49481b55aaa7c9e9047d78f1c395b86538f7 ;;
  051f90ad284d52b366aa56d729367f89c66c0b4d) new_rev=6ceb3b546efa62feb61bc37ee15877f314291fdf ;;
  8d17998a49e08ffbc3d7ff24ba0df88819928572) new_rev=0bc631bee51762b2703c5d41e5121ccf6850fcd2 ;;
  *)
    echo "::notice title=whatsapp-rust pin changed::Upstream pins whatsapp-rust at ${old_rev:-an unknown commit}, which scripts/repin-whatsapp-rust.sh has no commit for, so it left it alone and large-group first sends are slow again. Rebase Goodly58/whatsapp-rust's one-request group check onto the new pin and add it to the script, or remove the script once upstream asks for a group's members in one request."
    exit 0
    ;;
esac
old_dep="whatsapp-rust = { git = \"https://github.com/oxidezap/whatsapp-rust\", rev = \"$old_rev\""
new_dep="whatsapp-rust = { git = \"https://github.com/Goodly58/whatsapp-rust\", rev = \"$new_rev\""
old_source="git+https://github.com/oxidezap/whatsapp-rust?rev=$old_rev#$old_rev"
new_source="git+https://github.com/Goodly58/whatsapp-rust?rev=$new_rev#$new_rev"

# Literal replacements by perl: the bash 3.2 macOS ships takes hours over
# ${lock//…} on a lockfile this size.
OLD=$old_dep NEW=$new_dep perl -pi.bak -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/' Cargo.toml
OLD=$old_source NEW=$new_source perl -pi.bak -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' Cargo.lock
rm -f Cargo.toml.bak Cargo.lock.bak

if grep -qF "$old_source" Cargo.lock || ! grep -qF "$new_source" Cargo.lock; then
  echo "::error title=whatsapp-rust pin::Cargo.lock still names the old whatsapp-rust source"
  exit 1
fi
echo "whatsapp-rust now at Goodly58/whatsapp-rust ${new_rev:0:7} (${old_rev:0:7} plus one-request group checks)"
