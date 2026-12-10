# summary: Install git-lfs (large files in git: Hugging Face model and dataset repos) and turn it on for your user
# check:   git-lfs on PATH is pixi's, and git has its filter (filter.lfs.process) in any config
# notes:   conda-forge's git-lfs, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Runs `git lfs install --skip-repo` (writes the
#          lfs filter to ~/.gitconfig) only when no config git reads has it yet,
#          e.g. a server whose /etc/gitconfig already sets it is left alone.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

check() { pixi_exposes git-lfs && lfs_filter_set; }

run() {
  pixi_exposes git-lfs || pixi_install git-lfs
  git lfs version
  lfs_filter_set || git lfs install --skip-repo
}

upgrade() { pixi_update git-lfs; }

lfs_filter_set() { [ -n "$(git config --get filter.lfs.process)" ]; }
