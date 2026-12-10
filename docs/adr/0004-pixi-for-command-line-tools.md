# Command-line Tools come from conda-forge through pixi

Tools that conda-forge packages (git, git-lfs, gh, lazygit, delta, btop, dust,
fzf, zoxide, ripgrep, fd, jq) are installed with `pixi global install`, each in
its own environment under `~/.pixi/envs/`, exposed in `~/.pixi/bin`, which the
pixi Step puts first on PATH. Each such Action is `check: pixi_exposes CMD`,
`run: pixi_install PKG`, `upgrade: pixi_update PKG` (`lib/pixi.sh`).

The deciding Tool is git. Upstream ships source only, and a source build needs a
compiler and the zlib and libcurl headers that a server without root often
lacks. The widely used rootless routes all install a prebuilt binary from a
distro-independent channel; of those, conda-forge (through pixi or micromamba)
is the only one with no root or fixed prefix: Homebrew on Linux needs
`/home/linuxbrew` or a prefix no longer than it and calls that unstable
(Homebrew docs/Support-Tiers.md), and Nix needs root once to create `/nix`.
Before this, the other Tools were each fetched from GitHub releases with their
own asset naming per architecture, and delta, btop and dust had no published
checksums to verify; conda packages are verified against the channel's hashes,
and one install and update path replaces seven.

Not moved: claude and uv update themselves with their vendors' installers
(uv also runs the Python Steps, so pixi would only lengthen that chain); nvitop
and hf are Python tools that uv manages; codex and herdr keep their vendors'
installers.

## Consequences

- conda-forge follows upstream within days, not hours: a bot opens the version
  bump. For git it took 1 to 16 days over the five releases to 2.56.1 (Feb to
  Nov 2026, from GitHub, kernel.org and api.anaconda.org dates). It packages
  only the newest release line.
- conda-forge's git reads `~/.pixi/envs/git/etc/gitconfig` (its CA bundle path)
  as its system config, not `/etc/gitconfig`. The git Step adds an include of
  `/etc/gitconfig` there and restores it after `pixi global update git`, which
  rewrites the file.
- `pixi global` exposes Tools only in `$PIXI_HOME/bin`; the Pipeline honours
  `PIXI_HOME` and otherwise uses `~/.pixi`.
- `bootstrap.sh` still needs the system's git to clone this repo; the git Step
  then puts the latest one ahead of it.
- Moving a Tool to pixi deletes the copy the Pipeline installed before in
  `~/.local` (pixi_install's STALE paths), which pixi's copy would shadow and
  nothing would update again.
