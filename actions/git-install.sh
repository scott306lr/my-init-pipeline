# summary: Install the latest git with pixi (conda-forge build), ahead of the system's git on PATH
# check:   git on PATH is pixi's, and it reads /etc/gitconfig
# notes:   git upstream ships source only; conda-forge's build needs no root or
#          compiler. It reads ~/.pixi/envs/git/etc/gitconfig as its system
#          config (that file holds its CA bundle path) instead of /etc/gitconfig,
#          so this Step adds an include of /etc/gitconfig there: a server's
#          proxy, safe.directory or git-lfs settings keep working. ~/.gitconfig is
#          read as before. An update rewrites that file, so Upgrade restores the
#          include; after a `pixi global update` of your own, the Check finds it
#          gone and `./init.sh run git` puts it back. The system's git stays.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

SYSTEM_GITCONFIG=/etc/gitconfig

check() { pixi_exposes git && includes_system_config; }

run() {
  pixi_install git
  include_system_config
  git --version
}

upgrade() {
  pixi_update git
  include_system_config
  git --version
}

# env_gitconfig — the system config file of pixi's git.
env_gitconfig() { printf '%s\n' "$(pixi_home)/envs/git/etc/gitconfig"; }

includes_system_config() {
  git config --file "$(env_gitconfig)" --get-all include.path 2>/dev/null | grep -qxF "$SYSTEM_GITCONFIG"
}

# include_system_config — make pixi's git read /etc/gitconfig too. git skips an
# include whose file is missing, so this holds before the server has one.
include_system_config() {
  includes_system_config || git config --file "$(env_gitconfig)" --add include.path "$SYSTEM_GITCONFIG"
}
