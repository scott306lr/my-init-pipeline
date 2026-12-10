# summary: Install dust (what is using the disk: `dust ~` / `dust -d 2 /data`)
# check:   dust on PATH is pixi's
# notes:   conda-forge's dust, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the copy earlier
#          versions of the Pipeline put in ~/.local/bin.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes dust; }

run() {
  pixi_install dust "$HOME/.local/bin/dust"
  dust --version
}

upgrade() { pixi_update dust; }
