# nix

One flake for two machines:

- `bluebox`: NixOS desktop (AMD Ryzen 5 5600G, Radeon RX 6650 XT, COSMIC)
- `max`: macOS laptop, managed with nix-darwin

`just` on its own lists the recipes for the machine you run it on.

## Layout

| Path             | Owns                                                        |
| ---------------- | ----------------------------------------------------------- |
| `hosts/bluebox/` | The machine: disks, locale, users, generated hardware       |
| `hosts/max/`     | The laptop: enabled features, packages, casks               |
| `modules/nixos/` | System features: boot, desktop, audio, gaming, networking   |
| `modules/darwin/` | macOS features: Homebrew, fish, system basics              |
| `home/`          | The user, via home-manager: `linux.nix` and `darwin.nix`, sharing `common.nix` |
| `pkgs/`           | Packages that are not in nixpkgs                            |
| `tests/`          | NixOS VM tests, run by `nix flake check`                    |
| `parts/`         | flake-parts modules: hosts, packages, formatting, devshell  |

## Using these modules

The flake exports single features to import into your own configuration. It
does not export the hosts, my git and jj identity, or my dotfiles.

| Output          | Modules |
| --------------- | ------- |
| `nixosModules`  | `gaming`, `guitar`, `low-latency`, `server` |
| `darwinModules` | `fish`, `homebrew` |
| `homeModules`, Linux and macOS | `agents`, `bat`, `cli`, `cloud`, `editor`, `fish`, `git-tools`, `kubernetes`, `packages`, `rex`, `starship`, `toolchains` |
| `homeModules`, Linux only | `clipboard`, `desktop`, `gaming`, `guitar`, `shell` |
| `homeModules`, macOS only | `containers` |

```nix
inputs.dsrojo.url = "github:danielsrojo/nix";

imports = [ inputs.dsrojo.nixosModules.gaming ];
local.gaming.enable = true;
```

The packages in `pkgs/` are also available as `overlays.default`. The modules
do not need you to add it.

No `specialArgs` are needed. The modules are tested against the nixpkgs
revisions in `flake.lock`.

Modules with a `local.<name>.enable` option do nothing until it is set:
`gaming`, `guitar`, `server`, `fish` and `homebrew` (darwin), and
`local.audio.lowLatency.enable` for `low-latency`.

What you have to provide:

- **Home Manager:** the NixOS `gaming` and `guitar` modules add their user
  tools only when the Home Manager NixOS module is imported too.
- **PipeWire:** `low-latency` and `guitar` tune it but do not enable it.
- **`audio` group:** add your user to it, or the realtime limits from
  `low-latency` do not apply to you.
- **`system.primaryUser`:** required by `homebrew`.
- **Unfree packages:** allow `steam` and `steam-unwrapped` (`gaming`),
  `reaper` (`guitar`), `obsidian` (`desktop`), `databricks-cli` and `packer`
  (`cloud`).
- **gtk2:** `guitar` needs
  `nixpkgs.config.problems.handlers."gtk+".broken = "warn";`.
- **Where to put `nixpkgs.config`:** the unfree and gtk2 settings reach Home
  Manager modules only with `home-manager.useGlobalPkgs = true`. Without it,
  set them inside your Home Manager configuration.

`homeModules.rex` installs [Rex](https://superlogical.com), which is
proprietary. Its flake allows the package itself, so your unfree settings do not
block it. Unless `programs.ssh.enable` is true, it warns that the ssh guard is
missing; `programs.rex.sshGuard = false` hides that. It already imports the
upstream Rex module, so do not import that one too.

Some modules also change system settings:

- `low-latency` turns off `services.system76-scheduler`, which COSMIC turns on,
  and boots the kernel with `preempt=full`.
- `server` disables sleep, suspend, hibernate and hybrid sleep.

`homebrew` leaves packages you installed yourself alone. Set
`homebrew.onActivation.cleanup` to change that.

## Low latency audio

`modules/nixos/low-latency.nix` is a module with typed options:

```nix
local.audio.lowLatency = {
  enable = true;
  quantum = 256;
  minQuantum = 64;
};
```

`tests/low-latency.nix` boots a VM and checks that the realtime limits, the
PipeWire quantum and full preemption are in effect. Run it on Linux:

```sh
nix build -L .#checks.x86_64-linux.low-latency
```

## Division of labour

| Manager  | Owns                       |
| -------- | -------------------------- |
| **nix**  | Everything above           |
| **stow** | Other dotfiles, in the `dotfiles` repo |

git, jj, bat, atuin, zoxide, direnv, starship and the fish plugins are configured
through home-manager, in `home/`.

The fish, ghostty, zellij, mise and nvim configs live in `home/config/`.
`home/dotfiles.nix` links them out of the store, so edits apply without a
rebuild. Adding a new fish or ghostty file needs a line there and a switch.
The checkout is expected at `~/code/github.com/danielsrojo/nix`; set
`local.dotfiles.checkout` if it is somewhere else. Rolling back a generation
does not revert these files.

On a machine that still has Stow links, such as `bluebox`, do this in order:

1. In `dotfiles`, look for per-machine files that are not tracked
   (`git status --ignored`): `fish/conf.d`, `fish/functions`,
   `fish/fish_variables`, `jj/conf.d`, `ghostty/config.local`,
   `nvim/lazyvim.json` and `nvim/lua/config/local.lua`.
2. Pull this repo.
3. Move aside, to a backup, everything home-manager now owns under `~/.config`,
   whether it is a link or a real directory holding links: `fish`, `ghostty`,
   `zellij`, `mise`, `nvim`, `git`, `jj`, `bat` and `starship.toml`.
4. `just switch`.
5. Copy the per-machine files from step 1 into the new `~/.config` locations
   (the nvim ones into `home/config/nvim/`, where they are ignored).
6. Only then pull `dotfiles`, and move any leftover `ghostty`, `zellij`, `mise`
   or `nvim` folder out of it, or `stow` will abort on the conflict.

That is the whole table now. On Arch it had four rows: pacman owned the
system, mise owned language runtimes and pinned CLIs, and nix was confined to
user-level CLI tooling to stay out of pacman's way. Three of those rows
existed only to keep managers from fighting, and none of them survives the
move.

home-manager is wired in as a NixOS module, so one `just switch` applies the
system and the user profile together. There is no separate `home-manager`
command and no standalone activation step.

## Why not devShells for everything?

Where a project has a flake, such as this one, direnv loads its devShell. What
stays outside:

- **mise**: the version pins belong to the team repos and their CI. A private
  devShell would be a second copy that drifts.
- **`~/.local/bin`**: rex and herdr link their own binaries there.
- **`$GOPATH/bin`**: where `go install` puts things.
- **`~/.bun/bin`**: a few agent tools installed with bun, not moved to nix yet.

## Usage

```sh
just switch       # apply
just boot         # apply on next boot (kernel or driver changes)
just test         # activate without making it the boot default
just build        # evaluate without activating
just diff         # build, then list the package changes vs. the running system
just update       # bump all flake inputs
just update-pkgs  # bump nixpkgs only
just generations  # list system generations
just fmt          # format and lint
just check        # run the same checks as CI
just gc           # expire generations older than 90 days, collect garbage
```

Adding a package: put it in `home.packages` in the file under `home/` for its feature (user tooling) or
`environment.systemPackages` in `hosts/bluebox/` (needed before a login shell
exists), then
`just switch`. Search names with `nix search nixpkgs <term>`.

Rolling back: pick the previous entry in the systemd-boot menu, or
`just generations` and `sudo nixos-rebuild switch --rollback`.

## nh

`nh` is in `home/packages.nix`, and the `just` recipes use it on both hosts. It
wraps `nixos-rebuild` and `darwin-rebuild` and adds build progress
(nix-output-monitor), a package diff against the running system after every
build (nvd), and an optional confirmation before activating (`--ask`). It
calls `sudo` itself, only for the activation step, so it is run as the normal
user.

```sh
nh os switch .                  # build, show the diff, activate
nh os switch . --ask            # same, but confirm before activating
nh os boot .                    # activate on next boot
nh os test .                    # activate without making it the boot default
nh os build .                   # build and diff only
nh os switch . --update         # bump all flake inputs, then switch
nh clean all --keep-since 90d   # expire old generations, collect garbage
nh search <term>                # search nixpkgs
```

`.` is the flake, so run these from the repo root. The host defaults to the
hostname (`bluebox`), so `#bluebox` is not needed; `-H bluebox` pins it
explicitly.

## Neovim

Mason is **disabled**, in `home/config/nvim/lua/plugins/mason.lua`. The
servers, formatters and linters it managed come from `home/editor.nix` instead;
LazyVim configures whatever it finds on `PATH`, so `lazyvim.json` needs no
changes.

The exception is codelldb, which nixpkgs ships only as a VS Code extension.
Dropped rather than pull an editor extension in for a single debug adapter —
`lldb` covers it if stepping through Rust ever comes up.

The trade: adding a language is an edit-and-rebuild rather than
`:MasonInstall`, and versions track nixpkgs rather than upstream. In exchange
the toolchain is pinned by `flake.lock`, rolls back with the system
generation, and stops being undeclared mutable state under
`~/.local/share/nvim/mason`.

Two names differ from Mason's: `goimports` ships inside `gotools`, and
`json-lsp` is `vscode-langservers-extracted`.

## nix-ld

Enabled, though nothing here depends on it. It exists so that a prebuilt
binary downloaded by hand still runs. Without it they fail with `No such file
or directory` naming a file that plainly exists -- the missing piece is the
ELF interpreter at `/lib64/ld-linux-x86-64.so.2`, which NixOS has no reason
to provide.

## direnv

`programs.direnv` in `home/common.nix`, not a bare package, so that **nix-direnv**
comes with it. nix-direnv caches the evaluated devshell and registers a GC
root for it; without that, `just gc` collects every project's shell each week
and the next `cd` rebuilds it from scratch.

The fish hook comes from home-manager, which owns `~/.config/fish/config.fish`.
That file sources `env.fish` from `home/config/fish/`.

## Finding packages

`nix-index-database` is a flake input carrying a prebuilt index, so
`nix-index` never has to be run locally. It arrives as the **NixOS** module.

```sh
nix-locate bin/ffmpeg   # which package provides a file
, cowsay hello          # run a program once without installing it
```

It also sets `programs.command-not-found.enable = false`. That one is
channel-based and can only error on a flakes system; a mistyped command now
suggests the package that would provide it.

## Games

`/mnt/games` is the secondary SSD, mounted by UUID with `nofail`. It is the
same ext4 filesystem and the same registered Steam library that Arch used;
the migration does not touch it. Steam is native, via `programs.steam.enable`.

`gamemode` is a system daemon (it needs polkit rules to renice), so it is in
`modules/nixos/gaming.nix`. Nothing uses it until a title asks: set the launch
option to `gamemoderun %command%`, or `mangohud gamemoderun %command%` to get
the overlay too. `protontricks` is for the titles that need a DLL dropped
into their Proton prefix.

## Containers

podman only. Workloads are Quadlets in `~/.config/containers/systemd/`,
managed through `systemctl --user`, and carry over unchanged.

## macOS (`max`)

```sh
just diff     # preview everything activation would change
just switch   # activate (prompts first, zap removes undeclared packages)
```

Command line tools are in `home/`, one file per feature, and GUI apps in
`hosts/max/packages.nix`.

Homebrew packages are declared in `hosts/max/homebrew.nix`. `nix-homebrew`
installs and pins brew and its third-party taps, and nix-darwin runs
`brew bundle` on activation. Activation neither refreshes the catalog nor
upgrades anything; use `just brew-upgrade`. Taps are flake inputs, updated by
`just update-inputs`.

`cleanup = "zap"` is on: anything installed by hand and not declared is removed
on the next activation, and for casks that also deletes app data. Run
`just diff` before switching.

Nix itself is configured in `modules/darwin/nix.nix` through Determinate's
nix-darwin module, so `/etc/nix/nix.custom.conf` is generated and not edited by
hand. Garbage collection is Determinate's automatic collector, which does not
expire old generations; `just gc` removes those older than 90 days.

The installer leaves its own `nix.custom.conf`, which activation will not
overwrite. Move it aside once before the first switch:

```sh
sudo mv /etc/nix/nix.custom.conf /etc/nix/nix.custom.conf.before-nix-darwin
```

On a fresh machine, install Determinate Nix, clone this repo and run this once,
because neither `just` nor `darwin-rebuild` is there yet:

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#max
```

`claude-code` and `opencode` come from
[llm-agents.nix](https://github.com/numtide/llm-agents.nix): see
[docs/ai-clis.md](docs/ai-clis.md).

## Licence

[MIT](LICENSE)
