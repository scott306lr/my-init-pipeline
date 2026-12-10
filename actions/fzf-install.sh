# summary: Install fzf (fuzzy finder: Ctrl-R history, Ctrl-T files, Alt-C dirs; powers zoxide's zi)
# check:   fzf on PATH is pixi's, and its `fzf --bash` hook is in the managed env file
# notes:   conda-forge's fzf, installed with `pixi global`; Upgrade moves it to
#          conda-forge's latest. Deletes the copy earlier versions of the Pipeline
#          put in ~/.local/bin. Key bindings come from `fzf --bash` (fzf >= 0.48),
#          added for interactive shells via add_shell_init.

# shellcheck source=lib/pixi.sh
. "$MIP_ROOT/lib/pixi.sh"

FZF_INIT='command -v fzf >/dev/null && eval "$(fzf --bash)"'

check() { pixi_exposes fzf && env_has_shell_init "$FZF_INIT"; }

run() {
  pixi_exposes fzf || pixi_install fzf "$HOME/.local/bin/fzf"
  fzf --version
  add_shell_init "$FZF_INIT"
}

upgrade() { pixi_update fzf; }
