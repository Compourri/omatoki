#!/usr/bin/env bash
# Launch the layout preview harness.
#
# Quickshell maps the `qs` import root to the config folder, while this repo
# relies on Omarchy's `qs.Commons` and `qs.Ui` singletons. We therefore build
# a small runtime config in $XDG_RUNTIME_DIR that links the shared component
# folders and Omarchy's modules beside the preview entry point.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
omarchy_shell="${OMARCHY_PATH:-/usr/share/omarchy}/shell"
root="${XDG_RUNTIME_DIR:-/tmp}/omatoki-preview"

rm -rf "$root"
mkdir -p "$root"

cp "$repo/preview/shell.qml" "$root/shell.qml"
cp "$repo/preview/PreviewCard.qml" "$root/PreviewCard.qml"

ln -s "$repo/components" "$root/components"
ln -s "$repo/models" "$root/models"
ln -s "$repo/scripts" "$root/scripts"
ln -s "$repo/styles" "$root/styles"
ln -s "$omarchy_shell/Commons" "$root/Commons"
ln -s "$omarchy_shell/Ui" "$root/Ui"

exec quickshell -p "$root" "$@"
