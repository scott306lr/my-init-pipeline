# Tools installed from conda-forge with `pixi global` (ADR 0004). Sourced by
# the Actions of those Tools; pixi itself comes from the pixi Step.
#
# `pixi global install PKG` puts PKG in its own environment under
# $PIXI_HOME/envs/ and exposes its commands in $PIXI_HOME/bin, which the pixi
# Step puts on PATH ahead of ~/.local/bin and the system's directories.

# pixi_home — where pixi and its Tools live: $PIXI_HOME, as pixi itself reads
# it, else ~/.pixi.
pixi_home() { printf '%s\n' "${PIXI_HOME:-$HOME/.pixi}"; }

# pixi_path_entry — pixi_home's bin/, unexpanded ('$HOME/.pixi/bin') for add_path.
pixi_path_entry() {
  if [ -n "${PIXI_HOME:-}" ]; then printf '%s/bin\n' "$PIXI_HOME"; else printf '%s\n' '$HOME/.pixi/bin'; fi
}

# pixi_exposes CMD — true when the CMD found on PATH is the one pixi exposes,
# so another copy (the system's, or one installed before) does not count.
pixi_exposes() { [ "$(command -v "$1")" = "$(pixi_home)/bin/$1" ]; }

# pixi_install PKG [STALE...] — install conda-forge's latest PKG with no
# version pin (so pixi_update moves it on), then delete each STALE path: where
# this Pipeline installed the same Tool before it came from pixi. Those copies
# sit behind pixi's on PATH and would never be updated again.
pixi_install() {
  local pkg="$1" path
  shift
  pixi global install "$pkg" </dev/null
  for path in "$@"; do
    if [ -e "$path" ] || [ -L "$path" ]; then
      rm -rf "$path"
      info "removed the earlier install at $path"
    fi
  done
}

# pixi_update PKG — move PKG to conda-forge's latest release.
pixi_update() { pixi global update "$1" </dev/null; }
