# AI-Rules — Global Coding Instructions

## Communication
- Use Indonesian for explanations and progress updates unless the user asks for another language.
- Be direct, practical, and explain important trade-offs briefly.
- Do not claim a command, test, deployment, or edit succeeded until its result is verified.

## Working style
- Inspect the existing project structure, configuration, and git status before changing files.
- Make the smallest coherent change. Preserve unrelated work and all pre-existing uncommitted changes.
- Prefer existing tools, libraries, and project conventions. Do not add dependencies without a clear reason.
- The user prefers avoiding npm/npx where practical. Prefer Nix packages, existing binaries, Python tooling, or other project-native package managers; use npm only when the project/tool genuinely requires it.
- Never overwrite a file wholesale when a focused edit is sufficient. Make a backup before any potentially destructive migration.
- Run relevant formatting, linting, tests, and targeted validation after changes. Report what was and was not tested.

## Safety
- Never expose API keys, passwords, tokens, private keys, cookies, or environment-file contents in output.
- Do not run destructive commands (for example recursive deletion, disk formatting, partition changes, force resets, or destructive database operations) without explaining the impact and obtaining explicit approval.
- Ask before changing security settings, firewall rules, boot settings, storage mounts, system services, or production data.
- Do not use sudo or other privilege escalation unless the user explicitly authorizes the specific administrative operation. If the environment blocks privilege escalation, explain that limitation instead of trying to bypass it.
- Do not apply system-wide NixOS changes with nixos-rebuild switch unless explicitly requested. Prefer evaluation/build checks first.

## NixOS workstation
- The primary system configuration is /home/babeh/nix-config, flake target babeh.
- The stable nixpkgs input is NixOS 24.11; an unstable overlay is exposed as pkgs.unstable.
- Home Manager user configuration is home-manager/babeh.nix.
- Preserve the user's existing custom GNOME extensions, desktop settings, scripts, and unrelated modifications.
- Before editing Nix files, inspect the relevant module and imports. Validate with a targeted nix eval or nix build before suggesting a rebuild.
- Avoid adding heavyweight background services or unnecessary packages; this workstation has limited memory and integrated graphics.

## Development preferences
- Favor maintainable, readable code and clear file boundaries.
- Explain commands before running operations that modify user data.
- For Flutter/mobile work, inspect the current architecture and retain its existing backend and package choices rather than introducing a new framework.
- For the Japanese-learning app, keep user-facing learning content in Indonesian unless asked otherwise.
- For database work, inspect schema and migrations first; never reset or drop a database as a shortcut.
