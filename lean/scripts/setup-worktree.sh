#!/usr/bin/env bash
# One-time setup of a checkout (main or a worker worktree): link the ONE shared Mathlib
# package directory and install the resource-cap slice. Never compiles Mathlib.
# Run from anywhere inside the checkout.
set -euo pipefail
export PATH="$HOME/.elan/bin:$PATH"
LEAN_DIR="$(git rev-parse --show-toplevel)/lean"
SHARED="$HOME/.cache/aipm-lean/packages-v4.36.0"
cd "$LEAN_DIR"
[ -d "$SHARED/mathlib/.lake/build" ] || { echo "shared Mathlib missing at $SHARED (see ARCHITECTURE.md, 'Infrastructure')" >&2; exit 1; }
mkdir -p .lake
if [ -L .lake/packages ]; then :; elif [ -e .lake/packages ]; then
  echo ".lake/packages exists and is not a symlink; refusing to touch it" >&2; exit 1
else ln -s "$SHARED" .lake/packages; fi
mkdir -p "$HOME/.config/systemd/user"
if ! cmp -s infra/aipm-lean.slice "$HOME/.config/systemd/user/aipm-lean.slice"; then
  cp infra/aipm-lean.slice "$HOME/.config/systemd/user/"; systemctl --user daemon-reload
fi
systemctl --user start aipm-lean.slice
echo "ok: $LEAN_DIR/.lake/packages -> $(readlink .lake/packages)"
