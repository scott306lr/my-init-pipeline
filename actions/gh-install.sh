# summary: Install GitHub CLI (gh)
# check:   gh on PATH is pixi's
# notes:   conda-forge's gh, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the copy earlier
#          versions of the Pipeline put in ~/.local/opt/gh (linked from ~/.local/bin).

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes gh; }

run() {
  pixi_install gh "$HOME/.local/bin/gh" "$HOME/.local/opt/gh"
  gh --version
}

upgrade() { pixi_update gh; }
