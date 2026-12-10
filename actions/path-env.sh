# summary: Put ~/.local/bin on PATH via the managed env file, sourced from ~/.bashrc, and link `mip` there
# check:   ~/.local/bin exists, env.sh lists it, ~/.bashrc has the marker block, and ~/.local/bin/mip is this init.sh
# notes:   The only edit to ~/.bashrc is one marked block; every other Step adds
#          PATH entries with add_path, which writes ~/.config/my-init-pipeline/env.sh.
#          Runs first so the codex and uv installers see ~/.local/bin on PATH and
#          leave rc files alone. `mip` is a symlink to this checkout's init.sh, so
#          `mip update run --upgrade` works from any directory (as `brew` is on
#          PATH); a ~/.local/bin/mip that is not a symlink is yours and is left
#          alone, failing the Step.

MIP_LINK="$HOME/.local/bin/mip"

check() {
  [ -d "$HOME/.local/bin" ] && env_has_path '$HOME/.local/bin' && bashrc_hooked && mip_linked
}

run() {
  mkdir -p "$HOME/.local/bin"
  add_path '$HOME/.local/bin'
  hook_bashrc
  if [ -e "$MIP_LINK" ] && [ ! -L "$MIP_LINK" ]; then
    die "$MIP_LINK exists and is not a symlink; move it away so mip can be linked there"
  fi
  mip_linked || ln -sfn "$MIP_ROOT/init.sh" "$MIP_LINK"
}

mip_linked() { [ "$(readlink "$MIP_LINK")" = "$MIP_ROOT/init.sh" ]; }
