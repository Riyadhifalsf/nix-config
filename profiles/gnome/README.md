# GNOME profile backup / restore

GNOME is not part of the active system profile. XFCE is currently the active
desktop. The original GNOME configuration remains preserved in this repository.

Preserved configuration:

- `modules/desktop/gnome/` — GNOME system desktop and WhiteSur packages.
- `home-manager/desktop/gnome/` — GNOME dconf, themes, extensions, blur, dock,
  shortcuts, and related user-session configuration.
- `modules/display-manager/gdm.nix` — GDM and its custom greeter configuration.
- `flake.nix` — retains the GNOME Shell/theme overlay for a future return.

## Restore GNOME as the active desktop

1. In `hosts/babeh/default.nix`, remove the XFCE setting
   `services.xserver.desktopManager.xfce.enable = true;`, then add these imports:

   ```nix
   ../../modules/desktop/gnome
   ../../modules/display-manager/gdm.nix
   ```

   Remove the SDDM import if switching back to GDM.
2. In `home-manager/babeh.nix`, add `./desktop/gnome` to the `imports` list.
3. Rebuild with `sudo nixos-rebuild switch --flake .#babeh`.

The GNOME configuration files are preserved; they are not active while XFCE is
selected.
