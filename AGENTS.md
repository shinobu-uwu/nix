# Repository Guidelines

## Project Structure & Module Organization

This repository is a NixOS flake for the `nixos` host and a standalone Home Manager profile for `shinobu`. `flake.nix` defines inputs, overlays, both configurations, and `checks.x86_64-linux.home` / `checks.x86_64-linux.editor`.

System configuration lives in `configuration.nix`, with generated hardware settings in `hardware-configuration.nix`. `home/default.nix` imports user modules: `core.nix` manages session variables and MIME defaults; `packages.nix` manages desktop packages; `services.nix` manages user services; `desktop/` contains Niri, appearance, and Noctalia configuration; `programs/` contains shells, terminals, development tools, and Nixvim. Runtime assets live in `home/assets/`.

## Build, Test, and Development Commands

- `nix flake check --no-build`: evaluate system and Home Manager outputs and check derivations.
- `nix flake check`: build the standalone Home Manager and editor checks.
- `nix build .#homeConfigurations.shinobu.activationPackage --no-link`: build the user profile without activating it.
- `nix build .#nixosConfigurations.nixos.config.system.build.toplevel`: build the system closure without switching to it.
- `sudo nixos-rebuild switch --flake .#nixos`: apply the NixOS configuration to the local host.
- `nix run nixpkgs#home-manager -- switch --flake .#shinobu`: apply the Home Manager profile.
- `nix flake update`: update pinned inputs in `flake.lock`; review the lockfile diff before committing.

## Coding Style & Naming Conventions

Use idiomatic Nix with two-space indentation, small attribute sets, and trailing semicolons. Keep host-wide settings in `configuration.nix`; keep user settings in the appropriate module under `home/`. Name modules by domain. Prefer `with pkgs; [ ... ]` for package lists only when it improves readability. Format Nix files with `alejandra` when available, for example `nix run nixpkgs#alejandra -- .`.

## Testing Guidelines

There is no separate test suite. Treat Nix evaluation and actual builds as the required checks. Evaluation alone does not verify package compilation. Run `nix flake check` after structural changes, and build the affected output before switching. For hardware, boot, display manager, or shell changes, prefer building first and only then running `nixos-rebuild switch`.

## Commit & Pull Request Guidelines

Recent commits use very short uppercase or keyword summaries such as `MORE`, `NEOVIM`, and `JQ`. Keep summaries concise, but use a more descriptive subject when possible, such as `niri: adjust portal defaults` or `home: add formatter config`. Pull requests should describe the affected area, list validation commands run, call out lockfile updates, and mention any manual checks after switching.

## Security & Configuration Tips

Do not commit secrets, tokens, private keys, or machine-specific credentials. Be careful with `hardware-configuration.nix`, bootloader settings, user groups, and `allowUnfree`; changes there affect the whole machine. Keep generated build outputs and local result symlinks out of commits.

## Local Integration Details

- Nushell direnv and Carapace integration is provided by Home Manager; avoid adding duplicate hooks or replacing the generated external completer unintentionally.
- Markdown formatting uses Prettier because `markdownfmt` is not packaged by the current Nixvim formatter mapping. Indentation detection uses guess-indent.
- Use `services.displayManager.noctalia-greeter`; its package currently builds serially to avoid incomplete generated Wayland headers.
- JACK applications can use the `pw-jack` wrapper from `pipewire.jack`; avoid globally enabling JACK library injection.
- Build and switch are separate operations. Never switch or activate when the user requests build-only validation.
