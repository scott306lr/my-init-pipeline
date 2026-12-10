# summary: Install pixi (conda-forge package manager, no root) into ~/.pixi and put ~/.pixi/bin on PATH
# check:   pixi is in ~/.pixi/bin and env.sh puts ~/.pixi/bin on PATH
# notes:   https://pixi.sh/install.sh with PIXI_NO_PATH_UPDATE=1 (path-env owns
#          PATH; this Step adds ~/.pixi/bin with add_path) and PIXI_NO_TELEMETRY=1
#          (skips the installer's anonymous install ping). The Tools other Steps
#          install with `pixi global` are exposed in ~/.pixi/bin, which pixi ties to
#          PIXI_HOME. Upgrade uses `pixi self-update`.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

PIXI_INSTALLER_URL="${MIP_PIXI_INSTALLER_URL:-https://pixi.sh/install.sh}"   # override: tests

check() { [ -x "$(pixi_home)/bin/pixi" ] && env_has_path "$(pixi_path_entry)"; }

run() {
  run_installer "$PIXI_INSTALLER_URL" PIXI_HOME="$(pixi_home)" PIXI_NO_PATH_UPDATE=1 PIXI_NO_TELEMETRY=1
  add_path "$(pixi_path_entry)"
  pixi --version
}

upgrade() { pixi self-update; }
