# summary: Install lazygit (terminal UI for git: review, stage and commit agent-made changes)
# check:   lazygit on PATH is pixi's
# notes:   conda-forge's lazygit, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the copy earlier
#          versions of the Pipeline put in ~/.local/bin.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes lazygit; }

run() {
  pixi_install lazygit "$HOME/.local/bin/lazygit"
  lazygit --version
}

upgrade() { pixi_update lazygit; }
