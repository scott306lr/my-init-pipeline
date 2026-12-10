# summary: Install ripgrep (rg: fast recursive search that respects .gitignore)
# check:   rg on PATH is pixi's
# notes:   conda-forge's ripgrep, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes rg; }

run() {
  pixi_install ripgrep
  rg --version
}

upgrade() { pixi_update ripgrep; }
