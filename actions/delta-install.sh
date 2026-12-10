# summary: Install delta (syntax-highlighted git diffs) and make it git's pager unless one is set
# check:   delta on PATH is pixi's, and git has a core.pager (delta, or one you chose)
# notes:   conda-forge's git-delta, installed with `pixi global`; Upgrade moves it
#          to conda-forge's latest. Deletes the copy earlier versions of the
#          Pipeline put in ~/.local/bin. Sets, in ~/.gitconfig, core.pager=delta,
#          interactive.diffFilter and delta.navigate, but only when core.pager is
#          unset: an existing pager choice is kept.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes delta && [ -n "$(git config --global --get core.pager)" ]; }

run() {
  pixi_exposes delta || pixi_install git-delta "$HOME/.local/bin/delta"
  delta --version
  if [ -z "$(git config --global --get core.pager)" ]; then
    git config --global core.pager delta
    git config --global interactive.diffFilter 'delta --color-only'
    git config --global delta.navigate true
    info "git now pages diffs through delta"
  fi
}

upgrade() { pixi_update git-delta; }
