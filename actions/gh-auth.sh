# summary: Log gh in to GitHub (needed to clone the private claude setup repo) and make it git's login for github.com
# check:   gh auth status succeeds, and git's credential helper for github.com is a gh that exists
# interactive: yes
# notes:   Runs `gh auth login` on the terminal when gh is not logged in; choose the
#          protocol you clone with. A GH_TOKEN in the environment also counts as
#          logged in. Then `gh auth setup-git`, gh's documented way to let git
#          push and pull over https with gh's login. It writes the absolute
#          path of the gh binary as the helper in ~/.gitconfig (for pixi's gh,
#          ~/.pixi/envs/gh/bin/gh, which updates keep), so the Check fails when
#          that file is gone (the ~/.local/bin/gh of earlier versions), and a
#          Run rewrites it without asking anything.

check() { logged_in && helper_exists; }

# A human is needed only to log in; pointing git at gh needs none.
interactive() { ! logged_in; }

run() {
  logged_in || gh auth login
  helper_exists || gh auth setup-git
}

logged_in() { gh auth status >/dev/null 2>&1; }

# helper_exists — the gh that `gh auth setup-git` named (the last helper wins)
# is still an executable file.
helper_exists() {
  local gh
  gh="$(git config --global --get-all credential.https://github.com.helper |
    sed -n 's/^!\(.*\) auth git-credential$/\1/p' | tail -n 1)"
  [ -n "$gh" ] && [ -x "$gh" ]
}
