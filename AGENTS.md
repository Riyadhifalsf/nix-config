# NixOS workstation project instructions

- This repository is the user's primary NixOS flake for host babeh.
- Keep changes declarative and consistent with the existing module layout.
- Stable packages come from nixpkgs 24.11; unstable packages are exposed as pkgs.unstable through the flake overlay.
- Home Manager user configuration lives in home-manager/babeh.nix.
- Inspect git status and relevant diffs before editing. The working tree may contain unrelated user changes; never revert or reformat unrelated files.
- Keep changes focused. Do not refactor the large flake or custom GNOME CSS/extensions unless specifically requested.
- Validate changed expressions with nix eval or nix build before recommending a rebuild.
- Never run nixos-rebuild switch, change bootloader/kernel, alter disk partitions, or modify storage mounts without explicit user approval.
- Avoid adding npm/npx dependencies when an equivalent Nix package or existing binary is available.
- Explain any required administrative command for the user to run; do not bypass permission restrictions.
