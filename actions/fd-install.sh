# summary: Install fd (fast, friendly find: `fd pattern dir`)
# check:   fd on PATH is pixi's
# notes:   conda-forge's fd-find, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes fd; }

run() {
  pixi_install fd-find
  fd --version
}

upgrade() { pixi_update fd-find; }
