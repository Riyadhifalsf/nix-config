from pathlib import Path
import sys
profile, host_path, hm_path = sys.argv[1:]
host, hm = Path(host_path), Path(hm_path)
names = ('gnome', 'plasma', 'hyprland', 'xfce', 'cinnamon', 'mate', 'budgie', 'lxde', 'lxqt')
mapping = {
    'gnome': ('gnome', 'gdm'), 'plasma': ('plasma', 'sddm'),
    'hyprland': ('hyprland', 'sddm'), 'xfce': ('xfce', 'lightdm'),
    'cinnamon': ('cinnamon', 'lightdm'), 'mate': ('mate', 'lightdm'),
    'budgie': ('budgie', 'lightdm'), 'lxde': ('lxde', 'lightdm'),
    'lxqt': ('lxqt', 'lightdm'),
}
desktop, display = mapping[profile]
s = host.read_text()
for name in names:
    s = s.replace('    ../../modules/desktop/' + name + '\n', '')
for dm in ('gdm', 'sddm', 'lightdm'):
    s = s.replace('    ../../modules/display-manager/' + dm + '.nix\n', '')
marker = '    # Programs\n'
if marker not in s:
    raise SystemExit('Could not find Programs import marker in host config.')
insert = '    # ' + profile.upper() + ' desktop profile and display manager\n'
insert += '    ../../modules/desktop/' + desktop + '\n'
insert += '    ../../modules/display-manager/' + display + '.nix\n\n'
host.write_text(s.replace(marker, insert + marker, 1))
s = hm.read_text()
for name in names:
    s = s.replace('    ./desktop/' + name + '\n', '')
marker = '    ../modules/programs/zsh/zsh.nix\n'
if marker not in s:
    raise SystemExit('Could not find Home Manager desktop import marker.')
hm.write_text(s.replace(marker, marker + '    ./desktop/' + profile + '\n', 1))
