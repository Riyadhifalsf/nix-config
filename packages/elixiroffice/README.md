# ElixirOffice on NixOS

This package adds a Nix-managed launcher, desktop entry, official icon and a separate GitHub-release updater. The upstream AppImage is kept outside the Nix store at `${XDG_DATA_HOME:-$HOME/.local/share}/elixiroffice/ElixirOffice.AppImage`, so updates do not mutate immutable Nix store paths.

## Install on this NixOS configuration

The package is included by `home-manager/babeh.nix`. Apply the configuration with:

```sh
sudo nixos-rebuild switch --flake ~/nix-config#babeh
```

Then bootstrap/download the current release:

```sh
elixiroffice-update --update
```

## Update commands

```sh
elixiroffice-update --check
elixiroffice-update --update
```

A Home Manager user timer checks GitHub once per day and automatically installs a newer release when ElixirOffice is closed. If the app is running, the update is postponed to the next daily check. A desktop notification appears after a successful update. `--update` downloads the AppImage and publisher SHA256SUMS over HTTPS, verifies the SHA-256 before atomically replacing the installed file, then records the version. Documents and settings are not touched.

## Move to another NixOS computer

Copy/clone this `nix-config` repository, enable the same Home Manager user module, run the NixOS rebuild command above, then run `elixiroffice-update --update`. The updater downloads the correct x86_64 Linux AppImage from the official GitHub Releases API. The AppImage itself is intentionally not committed to Git (it is ~430 MB).
