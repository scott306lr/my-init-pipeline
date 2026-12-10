# summary: Install btop (CPU, memory, disk I/O and network monitor; nvitop covers GPUs)
# check:   btop on PATH is pixi's
# notes:   conda-forge's btop, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the copy earlier
#          versions of the Pipeline put in ~/.local/bin.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes btop; }

run() {
  pixi_install btop "$HOME/.local/bin/btop"
  btop --version
}

upgrade() { pixi_update btop; }
