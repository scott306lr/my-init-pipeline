# summary: Install jq (query and reshape JSON: configs, logs, API output)
# check:   jq on PATH is pixi's
# notes:   conda-forge's jq, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes jq; }

run() {
  pixi_install jq
  jq --version
}

upgrade() { pixi_update jq; }
