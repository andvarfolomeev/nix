# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

The Makefile picks `nixos-rebuild` or `darwin-rebuild` based on `uname`.

```bash
# Apply configuration to the running system
make run        # sudo nixos-rebuild switch --flake . --show-trace  (darwin-rebuild on macOS)

# Linux only: build and make default on next boot, without activating now
make boot       # sudo nixos-rebuild boot --flake .

# Activate without a bootloader entry (macOS: darwin-rebuild check --flake .)
make test       # nixos-rebuild test --flake .

# Update all flake inputs
make update     # nix flake update

# Format Nix files
nix fmt

# Evaluate without building
nix eval .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath
nix eval .#darwinConfigurations.andreis-MacBook-Pro.system.drvPath
```

## Architecture

Flake with four hosts, one user (`andrei`) on each:

- `nixos` — x86_64-linux desktop, `nixpkgs` = nixos-unstable. Uses home-manager (NixOS module), stylix, lanzaboote (secure boot), agenix, Jovian (Steam/Gaming Mode), knock-knock.
- `andreis-MacBook-Pro` — aarch64-darwin, nix-darwin on `nixpkgs-unstable`, with the matching `*-darwin` inputs (home-manager-darwin, stylix-darwin) on their master branches. Homebrew casks are declared in its `configuration.nix`.
- `utm` — aarch64-linux minimal VM for UTM on the mac (QEMU backend): dev VM with XFCE (started by hand via `startx`), home-manager + stylix (profiles `nixos/vm.nix`, `home/vm.nix`); disk layout via disko (`hosts/utm/disko.nix`), install steps in `hosts/utm/README.md`.
- `lima` — the same aarch64-linux dev VM, but in Lima on top of a nixos-lima image (`nixos-lima.nixosModules.lima`, GRUB, no disko); `hosts/lima/install.sh` creates it and rebuilds inside the VM, so the mac needs only brew. Reuses `hosts/utm/home.nix`.

### Directory Layout

```
hosts/
  nixos/                  # configuration.nix (users, nix settings, hardware imports,
                          #   sleep/hibernate), home.nix, hardware-configuration.nix
  andreis-MacBook-Pro/    # configuration.nix (nix-darwin, homebrew), home.nix
  utm/                    # minimal aarch64-linux VM for UTM
  lima/                   # same VM for Lima; install.sh brings it up

profiles/
  nixos/desktop.nix       # NixOS modules used by `nixos`
  darwin/macbook.nix      # nix-darwin modules used by the mac
  home/desktop.nix        # home-manager modules for `nixos`
  home/darwin.nix         # home-manager modules for the mac
  nixos/vm.nix            # NixOS modules used by `utm` and `lima`
  home/vm.nix             # home-manager modules for `utm` and `lima` (shell + Firefox)

modules/
  common/                 # modules shared by NixOS and nix-darwin (stylix.nix)
  nixos/                  # NixOS modules grouped by area: base/ (every host), boot/,
                          #   desktop-environments/, gaming/, jetbrains/, local-models/,
                          #   network/, self-contained-apps/, self-hosted/, virtualisation/
  nixos/hardware/         # AMD CPU/GPU, bluetooth, peripherals; imported directly by hosts/nixos
  darwin/                 # nix-darwin modules
  home/                   # home-manager modules (nvim/ holds the Lua config)

overlays/
  kotlin-lsp.nix          # pkgs.kotlin-lsp, built from overlays/pkgs/kotlin-lsp/
  hermes-agent.nix        # pkgs.hermes-agent from the `hermes-agent` input (nixos, mac)
  agents.nix              # pkgs.tmuxPlugins.agent-status from the `agents` input
                          #   (github:andvarfolomeev/agents); its Claude/Codex plugins are
                          #   installed from that marketplace by agents/claude.nix, codex.nix

secrets/                  # agenix: *.age files, recipients in secrets.nix
wallpapers/
```

### How Modules Work

There is no auto-discovery or custom lib. Modules are plain `.nix` files imported explicitly:

- Each profile lists the modules its host uses; each host's `configuration.nix` / `home.nix` imports its profiles.
- Adding a new module = create the file in the matching area directory (one service/program per file), then add it to the relevant profile(s).
- `home-manager` uses `useGlobalPkgs`, so overlays from the host's `nixpkgs.overlays` apply in home modules too. Clobbered files are moved to `*.hmbkp` (`overwriteBackup = true` replaces stale backups).

### Special Arguments

- `secretsDir` (NixOS) — path to `./secrets`, used for `age.secrets.<name>.file`.

### Unstable Packages

Use `pkgs.unstable.<name>` for packages that should come from unstable on both hosts:

Both hosts already track unstable, so each `configuration.nix` aliases `unstable = final` (no second nixpkgs): NixOS on nixos-unstable, macOS on nixpkgs-unstable.

### Stylix

Shared stylix settings live in `modules/common/stylix.nix`, imported by `profiles/nixos/desktop.nix` and `profiles/darwin/macbook.nix`. NixOS-only bits are in `modules/nixos/desktop-environments/style.nix`; per-user targets (e.g. `stylix.targets.qt.enable = false` on Plasma) are set in `hosts/*/home.nix`.
