#!/usr/bin/env bash
set -euo pipefail

repo="leag1234/ElixirOffice"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/elixiroffice"
appimage="$data_dir/ElixirOffice.AppImage"
version_file="$data_dir/version"
api="https://api.github.com/repos/$repo/releases/latest"
mode="prompt"
notify=0

case "${1:---help}" in
  --check) mode=check ;;
  --update) mode=update ;;
  --check-notify) mode=check; notify=1 ;;
  --help|-h)
    echo 'Usage: elixiroffice-update [--check|--update|--check-notify]'
    echo '  --check         Check GitHub for a newer release'
    echo '  --update        Check, verify and install the newest release'
    echo '  --check-notify  Check and show a desktop notification if an update exists'
    exit 0 ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

mkdir -p "$data_dir"
release="$(curl --fail --silent --show-error --location --retry 2 \
  -H 'Accept: application/vnd.github+json' -H 'User-Agent: elixiroffice-nixos-updater' "$api")"
latest_tag="$(jq -er '.tag_name' <<<"$release")"
latest_version="${latest_tag#v}"
current_version="$(cat "$version_file" 2>/dev/null || true)"
current_version="${current_version#v}"
asset_name="ElixirOffice-${latest_version}-x86_64.AppImage"
asset_url="$(jq -er --arg name "$asset_name" '.assets[] | select(.name == $name) | .browser_download_url' <<<"$release")"
checksums_url="$(jq -er '.assets[] | select(.name == "SHA256SUMS") | .browser_download_url' <<<"$release")"

if [[ -z "$current_version" && -x "$appimage" ]]; then
  echo 'Installed AppImage found, but its version is unknown. Reinstalling the latest release is recommended.'
fi

if [[ "$current_version" == "$latest_version" ]]; then
  echo "ElixirOffice is up to date ($latest_tag)."
  exit 0
fi

echo "Installed: ${current_version:-not installed}"
echo "Available: $latest_tag"
if [[ "$mode" == check ]]; then
  if (( notify )); then
    if command -v notify-send >/dev/null 2>&1; then
      notify-send 'ElixirOffice update available' "Version $latest_tag is available; it will be installed by the update task."
    fi
  else
    echo "Update available: run elixiroffice-update --update"
  fi
  exit 0
fi
# Do not replace the AppImage while ElixirOffice is open; the next scheduled
# run will retry after it has been closed.
if pgrep -f -- "$appimage" >/dev/null 2>&1; then
  echo 'ElixirOffice is running; automatic update postponed until it is closed.'
  exit 0
fi
if [[ "$mode" == prompt ]]; then
  read -r -p "Install ElixirOffice $latest_tag now? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || { echo 'Update cancelled.'; exit 0; }
fi

tmp="$(mktemp -d "$data_dir/.update.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
curl --fail --silent --show-error --location --retry 2 "$asset_url" -o "$tmp/$asset_name"
curl --fail --silent --show-error --location --retry 2 "$checksums_url" -o "$tmp/SHA256SUMS"
expected="$(awk -v name="$asset_name" '$2 == name {print $1; exit}' "$tmp/SHA256SUMS")"
[[ "$expected" =~ ^[a-fA-F0-9]{64}$ ]] || { echo 'No valid SHA-256 entry found in publisher checksum file.' >&2; exit 1; }
printf '%s  %s\n' "$expected" "$tmp/$asset_name" | sha256sum --check --status || {
  echo 'SHA-256 verification failed; installed version was not changed.' >&2; exit 1;
}
chmod 0755 "$tmp/$asset_name"
# Atomic replacement: never leave a partially downloaded AppImage at the live path.
mv -f "$tmp/$asset_name" "$appimage.new"
mv -f "$appimage.new" "$appimage"
printf '%s\n' "$latest_tag" > "$version_file.new"
mv -f "$version_file.new" "$version_file"
echo "ElixirOffice updated successfully to $latest_tag."
if command -v notify-send >/dev/null 2>&1; then
  notify-send 'ElixirOffice updated' "Successfully installed $latest_tag"
fi
