# nix

Declarative user packages for `bluebox`, via [home-manager] on Omarchy/Arch.

## Division of labour

| Manager       | Owns                                                                      |
| ------------- | ------------------------------------------------------------------------- |
| **nix**       | CLI and developer tooling (`home.nix`)                                     |
| **pacman**    | Kernel, drivers, hyprland, portals, fonts, GUI apps, anything Omarchy ships |
| **mise**      | Language runtimes and pinned CLIs (node, gh, claude, codex, ...)           |
| **stow**      | Dotfiles, in `~/.dotfiles`                                                 |

This is standalone home-manager, not NixOS. The system underneath is still
Arch, managed by pacman.

## Usage

```sh
just switch       # apply home.nix
just build        # evaluate without activating
just update       # bump all flake inputs (nixpkgs, home-manager)
just update-pkgs  # bump nixpkgs only
just generations  # list installed generations
just fmt          # format the nix files
just gc           # expire generations older than 30 days, collect garbage
```

Adding a package: put it in `home.packages` in `home.nix`, run `just switch`.
Search for names with `nix search nixpkgs <term>`.

Rolling back: `just generations`, then run the `activate` script of the
generation you want.

## PATH

`~/.nix-profile/bin` must precede `/sbin`, which on Arch is a symlink to
`/usr/bin`. This is set up in `~/.dotfiles/fish/config.fish`; bash gets it
from `/etc/profile.d/nix.sh` already. Without it, pacman's copy of every
duplicated tool wins.

## Deliberately still on pacman

`ripgrep` and `yt-dlp` are hard dependencies of `opencode` and `cliamp`.
`qrencode` is an *optional* dependency of `systemd` (QR output for
`systemd-cryptenroll`), not a hard one. pacman keeps its copies of all three;
nix also provides them and wins on PATH.

`git`, `clang`/`llvm`, `rustup` and `go` stay on pacman: they are the system
toolchain that AUR builds and Omarchy scripts expect.

`atuin` stays on pacman because nixos-unstable lags upstream far enough to
downgrade the history DB into an unreadable state. See the comment in
`home.nix`.

`podman` must stay pacman-only. It was briefly in `home.nix`, where nix's
5.8.6 shadowed pacman's 6.1.1 on PATH — leaving the interactive client a
major version behind the one the Quadlet generator drives against the same
container store. Removed 2026-09-12; do not add it back.

## Containers

podman is the only runtime on this host. The docker stack (`docker`,
`docker-buildx`, `docker-compose`, `ufw-docker`) was removed 2026-09-12:
`/var/lib/docker` was empty and the user was never in the `docker` group.

Workloads are podman Quadlets in `~/.config/containers/systemd/`.

`lazydocker` was dropped from `home.nix` on 2026-09-12: with docker gone it
had no Docker-compatible socket to talk to, and Quadlets are managed through
`systemctl --user`. If a TUI is ever wanted again, it needs podman's socket:

```sh
systemctl --user enable --now podman.socket
set -Ux DOCKER_HOST unix://$XDG_RUNTIME_DIR/podman/podman.sock
```

[home-manager]: https://nix-community.github.io/home-manager/
