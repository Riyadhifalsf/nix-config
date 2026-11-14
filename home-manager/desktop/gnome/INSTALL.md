# Installing the customized GNOME profile

This profile is integrated into the NixOS flake and the babeh host. From the
root of the nix-config repository, run:

    ./scripts/install-gnome-profile

The installer checks that it is running on NixOS, verifies the profile imports,
evaluates GNOME/GDM, and asks before running sudo nixos-rebuild switch.

Useful options:

- --build: build and validate without activating.
- --host NAME: select another host defined under hosts/.
- --switch: explicitly request activation.
- --yes: skip the final confirmation (use carefully).

For a safe first test, use ./scripts/install-gnome-profile --build.
The profile includes both system-level GNOME settings and the Home Manager
customizations, so it is deployed through the NixOS flake rather than a
standalone Home Manager switch.
