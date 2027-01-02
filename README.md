# nix

[![check](https://github.com/DanielSRojo/nix/actions/workflows/check.yml/badge.svg)](https://github.com/DanielSRojo/nix/actions/workflows/check.yml)

One flake for two machines:

- `bluebox`: NixOS desktop (AMD Ryzen 5 5600G, Radeon RX 6650 XT, COSMIC)
- `max`: macOS laptop, managed with nix-darwin

## Highlights

- **VM test:** [`tests/low-latency.nix`](tests/low-latency.nix) boots a NixOS VM
  and checks the realtime limits, the PipeWire quantum and full preemption.
- **Export tests:** [`tests/exports.nix`](tests/exports.nix) evaluates the
  exported modules outside these hosts, on Linux and macOS.
- **Custom packages:** [`pkgs/`](pkgs) holds what is not in nixpkgs, currently
  `aida-x` (guitar amp model player) and `omp` (coding agent), both for
  `x86_64-linux`.

CI runs `nix flake check` on Linux, and builds the `max` system and the export
tests on macOS.

## Layout

| Path              | Owns                                                                           |
| ----------------- | ------------------------------------------------------------------------------ |
| `hosts/bluebox/`  | The machine: disks, locale, users, generated hardware                          |
| `hosts/max/`      | The laptop: enabled features, packages, casks                                  |
| `modules/nixos/`  | System features: boot, desktop, audio, gaming, networking                      |
| `modules/darwin/` | macOS features: Homebrew, fish, system basics                                  |
| `home/`           | The user, via home-manager: `linux.nix` and `darwin.nix`, sharing `common.nix` |
| `pkgs/`           | Packages that are not in nixpkgs                                               |
| `tests/`          | NixOS VM tests, run by `nix flake check`                                       |
| `parts/`          | flake-parts modules: hosts, packages, formatting, devshell                     |

## Using these modules

The flake exports single features to import into your own configuration. It
does not export the hosts, my git and jj identity, or my dotfiles.

| Output                         | Modules                                                                                                            |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| `nixosModules`                 | `gaming`, `guitar`, `low-latency`, `server`                                                                        |
| `darwinModules`                | `fish`, `homebrew`                                                                                                 |
| `homeModules`, Linux and macOS | `agents`, `bat`, `cloud`, `editor`, `fish`, `git-tools`, `kubernetes`, `packages`, `rex`, `starship`, `toolchains` |
| `homeModules`, Linux only      | `clipboard`, `desktop`, `gaming`, `guitar`, `shell`                                                                |
| `homeModules`, macOS only      | `containers`                                                                                                       |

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

The low latency options are typed:

```nix
local.audio.lowLatency = {
  enable = true;
  quantum = 256;
  minQuantum = 64;
};
```

## Usage

`just` on its own lists the recipes for the machine you run it on.

```sh
just switch   # apply
just diff     # build, then list what would change
just update   # update flake inputs (on max, also upgrades brew and switches)
just fmt      # format and lint
just check    # run nix flake check
just gc       # remove generations older than 90 days, collect garbage
```

[`home/dotfiles.nix`](home/dotfiles.nix) links the fish, ghostty, mise and nvim
configs in `home/config/` out of the store, so edits apply without a rebuild and
rolling back a generation does not revert them. The checkout is expected at
`~/code/github.com/danielsrojo/nix`; set `local.dotfiles.checkout` if it is
somewhere else.

## macOS (`max`)

Homebrew `cleanup = "zap"` is on. The next activation removes anything installed
by hand and not declared, and for casks it also deletes app data. Run
`just diff` before switching.

On a fresh machine, install Determinate Nix and clone this repo. The installer
leaves a `nix.custom.conf` that activation will not overwrite, so move it aside.
Then run the first switch by hand, because `just` and `darwin-rebuild` are not
there yet:

```sh
sudo mv /etc/nix/nix.custom.conf /etc/nix/nix.custom.conf.before-nix-darwin
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#max
```

## Licence

[MIT](LICENSE)
