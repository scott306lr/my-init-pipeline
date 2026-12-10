# summary: Install zoxide (smarter cd: `z <partial dir>`) and hook it into interactive bash
# check:   zoxide on PATH is pixi's, and its `zoxide init bash` line is in the managed env file
# notes:   conda-forge's zoxide, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the binary and man pages earlier versions
#          of the Pipeline put in ~/.local. The init line goes into
#          ~/.config/my-init-pipeline/env.sh via add_shell_init (interactive shells
#          only), not into ~/.bashrc.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

ZOXIDE_INIT='command -v zoxide >/dev/null && eval "$(zoxide init bash)"'

check() { pixi_exposes zoxide && env_has_shell_init "$ZOXIDE_INIT"; }

run() {
  pixi_exposes zoxide || pixi_install zoxide "$HOME/.local/bin/zoxide" "$HOME"/.local/share/man/man1/zoxide*.1
  zoxide --version
  add_shell_init "$ZOXIDE_INIT"
}

upgrade() { pixi_update zoxide; }

note() { [ "$1" = upgraded ] || echo "zoxide: in a new shell, 'z <part of a dir>' jumps there; 'zi' picks interactively (needs fzf)."; }
