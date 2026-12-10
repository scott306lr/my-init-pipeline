# my-init-pipeline

One command brings a fresh Linux server to my working setup, as my own user, no
root needed: the latest git and git-lfs, gh, Claude Code (with my synced
`~/.claude`), Codex, herdr, uv and uv-managed Pythons, nvitop, zoxide, fzf,
lazygit, delta, btop, dust, ripgrep, fd, jq, the Hugging Face CLI with a shared
cache folder, and git's commit identity. Command-line Tools that conda-forge
packages come from [pixi](https://pixi.sh) (`~/.pixi/bin`, first on PATH).

## Quick start

On a new server, as yourself (not root):

```bash
curl -fsSL https://raw.githubusercontent.com/scott306lr/my-init-pipeline/main/bootstrap.sh | bash
```

A checklist opens with everything still to do ticked. Press **Enter** to run it
(**space** ticks or unticks a line). Answer the questions that come up (gh
login, which also lets git push and pull GitHub over https; Hugging Face cache
folder), then follow the **Notes** printed at the end,
usually:

```bash
source ~/.bashrc
claude          # then /login
codex login
```

Running it again is safe: anything already done is skipped.

## Everyday commands

The first Run links `mip` (this checkout's `init.sh`) into `~/.local/bin`, so
these work from any directory. A server set up before `mip` existed gets it from
one update run through the script itself:
`~/my-init-pipeline/init.sh update run --upgrade`.

| To | Run |
|---|---|
| Pick what to install or upgrade | `mip run` |
| Install everything, no checklist | `mip run -y` |
| Update this repo, then upgrade every installed tool | `mip update run --upgrade` |
| Update this repo, then pick in the checklist | `mip update run` |
| Install or redo one Step (and what it needs) | `mip run herdr` |
| Redo a Step that is already done | `mip run --force codex` |
| See every Step and whether it is done | `mip list` |
| Read what one Step does | `mip describe hf-cache` |
| Preview what a Run would do to each Step, changing nothing | `mip run --dry-run` |
| All commands and options | `mip help` |

In the checklist, ticking a Step that is already done upgrades it, and Steps
marked `opt` run only when you tick them.

## Hugging Face cache

Models and datasets go to one **cache folder** (`hub/` and `datasets/` inside
it), so all users of a server can share downloads. Your login token stays
private in `~/.cache/huggingface`. Pick the case that fits:

**Your own folder, shared with every user** (no sudo needed):

```bash
HF_CACHE_DIR=/shared/huggingface_cache HF_CACHE_SHARED=yes mip run hf-cache
```

**A folder only root can create, or one every user should get by default** (asks
for your sudo password):

```bash
HF_CACHE_DIR=/shared/huggingface_cache mip run hf-export hf-cache
```

**A folder someone else already shared** (uses it as it is):

```bash
HF_CACHE_DIR=/mnt/shared/huggingface_cache mip run hf-cache
```

**Just for you**, inside your home:

```bash
HF_CACHE_DIR=$HOME/.cache/huggingface mip run hf-cache
```

**Move to another folder** (your downloads move with you; a shared folder keeps
its files). `--force hf-cache` redoes the Step even though it is done; the
second `hf-cache` is the Step to run:

```bash
HF_CACHE_DIR=/data/hf mip run --force hf-cache hf-cache
```

**Root, without this repo** (shares the folder and makes it every user's default):

```bash
curl -fsSL https://raw.githubusercontent.com/scott306lr/my-init-pipeline/main/admin/share-hf-cache.sh | sudo bash -s -- /shared/huggingface_cache
```

Share only on a server whose users you trust: anyone can change any cached file,
including model code that `trust_remote_code` runs.

## Troubleshooting

**A Step failed.** Read its log, then run it again:

```bash
cat ~/.local/state/my-init-pipeline/runs/latest/<step>.log
mip run <step>
```

An Interactive Step (gh-auth, hf-cache, hf-export) prints to your terminal; its
log holds only what its Check printed and the result.

**"don't run my-init-pipeline as root".** Run it as yourself, without sudo. Steps
that need root ask for your password themselves.

**`update` says it cannot fast-forward.** Your checkout has local changes that
upstream also changed. See them, then keep or drop them:

```bash
cd ~/my-init-pipeline
git status                     # what is changed
git stash && mip update  # set the changes aside, then update (git stash pop brings them back)
```

**New tools aren't found, or an old `HF_HOME` is still set.** Open a new
terminal, or:

```bash
source ~/.bashrc
unset HF_HOME
```

Terminal multiplexers (tmux, herdr) keep the environment they started with;
restart their server (`herdr server stop`, then `herdr`) for new panes to pick
up changes.

**`claude-config` didn't pull my setup changes.** `~/my-claude-setup` has
uncommitted work; publish it with `/sync-claude`, then `mip run --upgrade`.

## Settings

Settings live in `config.sh`, each with a comment saying what it does: the
claude setup repo, git identity, the Hugging Face cache folder and the Python
versions. Give one for a single Run by putting it in front of the command, as in
the examples above:

```bash
MANAGED_PYTHON_VERSIONS="3.11 3.12" mip run python
```

Prefer this over editing `config.sh`: a local edit there blocks `update` when
upstream changes the file. An empty value (`VAR= mip …`) means "use the
default".

## How it works

`pipeline.conf` lists each **Step**, the **Action** that does its work
(`actions/<action>.sh`) and the Steps it requires. A **Run** checks each Step and
runs only what isn't done, in dependency order and in parallel where it can.
**Interactive** Steps take the terminal; without one they wait for a later Run.
**Optional** Steps (`hf-export`, the only one using sudo) run only when you
choose them. `mip run --dry-run` prints the **Plan**: for each Step,
whether the Run would run it, upgrade it, or skip it as done, na (does not
apply on this server), optional or deferred. Vocabulary: [GLOSSARY.md](GLOSSARY.md). Design decisions:
[docs/adr/](docs/adr/).

## Adding a Step

1. Write `actions/mytool-install.sh`. A Tool packaged on conda-forge comes from
   pixi ([ADR 0004](docs/adr/0004-pixi-for-command-line-tools.md)):

   ```bash
   # summary: Install mytool
   # check:   mytool on PATH is pixi's

   # shellcheck source=lib/pixi.sh
   . "$MIP_ROOT/lib/pixi.sh"

   check()   { pixi_exposes mytool; }  # 0 = done, 2 = not applicable here, else = to do
   run()     { pixi_install mytool; }
   upgrade() { pixi_update mytool; }
   note()    { [ "$1" = upgraded ] || echo "Log in with: mytool login"; }
   ```

   A Tool with its own installer that updates itself (claude, uv) uses that
   instead: `run() { run_installer https://example.com/install.sh; }`.

2. Add it to `pipeline.conf`, with the Steps it needs:

   ```
   mytool          mytool-install   pixi
   ```

3. Try it:

   ```bash
   mip describe mytool
   mip run mytool
   ```

Conventions every Action follows:

- `check()` (and `interactive()`, if defined) only look, never change anything;
  after `run()` the Check runs again and decides success.
- Change the shell setup only with `add_path`, `add_env`, `remove_env` and
  `add_shell_init`; they write `~/.config/my-init-pipeline/env.sh`, which
  `~/.bashrc` sources.
- Each function runs in a fresh `bash -eo pipefail` with `lib/common.sh`
  (helpers, documented there) and `config.sh` loaded. Logic two Actions share
  goes in `lib/`, in a file they source (as `lib/hf-cache.sh` is).
- `upgrade()`, `note()` and `interactive()` are optional: define one only when
  the Action has something to do there. The runner asks whether an Action
  defines a function before calling it; calling one it lacks is status 127.
- Header keys: `interactive: yes` if it may need a human, `optional: yes` if it
  should run only when chosen, `notes:` for anything `describe` should show.

## Tests

```bash
tests/run.sh                            # unit tests (bats 1.14.0, fetched into tests/.bats)
tests/admin.sh                          # cache sharing as root, in a container
tests/e2e.sh                            # real installs in a throwaway HOME
GH_TOKEN=$(gh auth token) tests/e2e.sh  # e2e including claude-config and herdr
tests/docker.sh                         # e2e in a clean ubuntu:22.04 container
```

CI uses shellcheck 0.8, which is stricter than newer versions on `A && B || C`.
Check with the same one before pushing:

```bash
uvx --from shellcheck-py==0.8.0.4 shellcheck -x init.sh bootstrap.sh lib/*.sh actions/*.sh admin/*.sh tests/*.sh config.sh
```

## Known caveats

- pixi's git reads its own system config (`~/.pixi/envs/git/etc/gitconfig`, which
  holds its CA bundle) instead of `/etc/gitconfig`. The `git` Step adds an
  include of `/etc/gitconfig` there; `pixi global update git` drops it, so after
  updating git yourself run `mip run git` (or use `mip run --upgrade`).
- conda-forge follows upstream releases within days, not hours, and packages
  only the newest release line ([ADR 0004](docs/adr/0004-pixi-for-command-line-tools.md)).
- herdr writes a SessionStart hook with this machine's absolute path into the
  shared `~/.claude/settings.json`. The `herdr` Step rewrites it to the `$HOME`
  form. Changes to herdr's hook script are real: publish them with `/sync-claude`.
- The claude setup repo's `install.sh` exits 0 even when a plugin marketplace
  fails to register; `claude-config` reports those as a Note.
- The checklist uses gum v0.17.0, because gum v2 ignores the space key
  ([ADR 0002](docs/adr/0002-gum-step-picker.md)).
