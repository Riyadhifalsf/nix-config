import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import St from 'gi://St';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Clutter from 'gi://Clutter';

export default class MenusPanelExtension extends Extension {
    enable() {
        this._button = new PanelMenu.Button(0.0, 'Menus', false);
        this._button.add_child(new St.Label({
            text: 'Menus',
            y_align: Clutter.ActorAlign.CENTER,
            style: 'font-weight: 600; padding: 0 9px;',
        }));

        this._sidebar = new St.BoxLayout({
            vertical: true,
            reactive: true,
            can_focus: true,
            style: 'width: 320px; padding: 18px; spacing: 12px; background-color: rgba(28,31,38,0.97); border: 1px solid rgba(255,255,255,0.22); border-radius: 18px;',
        });
        this._sidebar.set_width(320);
        this._sidebar.add_child(new St.Label({
            text: 'Menus',
            style: 'font-size: 20px; font-weight: 700; color: #ffffff; padding-bottom: 3px;',
        }));
        this._sidebar.add_child(new St.Label({
            text: 'Quick toggles',
            style: 'font-size: 12px; color: rgba(255,255,255,0.62); padding-bottom: 8px;',
        }));

        this._toggleStates = [];
        const items = [
            ['Wi-Fi', false], ['Bluetooth', true],
            ['Do Not Disturb', false], ['Night Light', true],
            ['Battery Saver', false], ['Airplane Mode', false],
        ];
        for (const [name, initial] of items) {
            const row = new St.BoxLayout({
                vertical: false,
                x_expand: true,
                style: 'padding: 10px 12px; spacing: 12px; background-color: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.12); border-radius: 11px;',
            });
            const label = new St.Label({
                text: name,
                x_expand: true,
                y_align: Clutter.ActorAlign.CENTER,
                style: 'font-size: 13px; color: #ffffff;',
            });

            const control = new St.Button({
                reactive: true,
                can_focus: true,
                track_hover: false,
                style: 'padding: 0; border: none; background-color: transparent;',
            });
            control.set_size(50, 30);

            const track = new St.Widget({
                reactive: false,
                width: 48,
                height: 26,
                style: 'background-color: #55585f; border-radius: 13px;',
            });
            const knob = new St.Widget({
                reactive: false,
                width: 20,
                height: 20,
                style: 'background-color: #ffffff; border-radius: 10px;',
            });
            track.add_child(knob);
            control.set_child(track);

            const state = { value: initial };
            const update = () => {
                track.set_style(`background-color: ${state.value ? '#34c759' : '#55585f'}; border-radius: 13px;`);
                knob.set_position(state.value ? 25 : 3, 3);
            };
            update();
            control.connect('clicked', () => {
                state.value = !state.value;
                update();
                this._addLog(`${name} switched ${state.value ? 'ON' : 'OFF'}`, 'SUCCESS');
            });

            row.add_child(label);
            row.add_child(control);
            this._sidebar.add_child(row);
            this._toggleStates.push(state);
        }


        // Best Performance now lives inside Menus instead of GNOME Quick Settings.
        const performanceRow = new St.BoxLayout({
            vertical: false,
            x_expand: true,
            style: 'padding: 10px 12px; spacing: 12px; background-color: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.12); border-radius: 11px;',
        });
        const performanceLabel = new St.Label({
            text: 'Best Performance',
            x_expand: true,
            y_align: Clutter.ActorAlign.CENTER,
            style: 'font-size: 13px; color: #ffffff;',
        });
        this._performanceButton = new St.Button({
            label: 'Checking…',
            style: 'padding: 6px 12px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 8px; font-size: 10px; font-weight: 700;',
        });
        this._performanceActive = false;
        this._setPerformanceButton = (active, label = null) => {
            this._performanceActive = active;
            this._performanceButton.set_label(label || (active ? 'ON' : 'OFF'));
            this._performanceButton.set_style(
                'padding: 6px 12px; color: #ffffff; background-color: ' +
                (active ? 'rgba(52,199,89,0.34)' : 'rgba(255,255,255,0.12)') +
                '; border: 1px solid ' +
                (active ? 'rgba(120,235,150,0.55)' : 'rgba(255,255,255,0.14)') +
                '; border-radius: 8px; font-size: 10px; font-weight: 700;'
            );
        };
        this._runPerformance = (action) => {
            try {
                const process = Gio.Subprocess.new(
                    ['/home/babeh/.local/bin/babeh-performance-mode', action],
                    Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE
                );
                process.communicate_utf8_async(null, null, (proc, result) => {
                    try {
                        const [ok, stdout, stderr] = proc.communicate_utf8_finish(result);
                        const state = (stdout || '').trim().split('\n').pop();
                        if (!ok || !['active', 'inactive'].includes(state)) {
                            this._setPerformanceButton(this._performanceActive, 'ERROR');
                            this._addLog('Best Performance gagal: ' + (stderr || '').trim(), 'ERROR');
                            return;
                        }
                        this._setPerformanceButton(state === 'active');
                        this._addLog('Best Performance ' + (state === 'active' ? 'diaktifkan' : 'dinonaktifkan'), 'SUCCESS');
                    } catch (error) {
                        this._setPerformanceButton(this._performanceActive, 'ERROR');
                        logError(error, 'Menus Best Performance');
                    }
                });
            } catch (error) {
                this._setPerformanceButton(this._performanceActive, 'ERROR');
                logError(error, 'Menus could not start Best Performance');
            }
        };
        this._performanceButton.connect('clicked', () => {
            this._setPerformanceButton(this._performanceActive, '…');
            this._runPerformance(this._performanceActive ? 'stop' : 'start');
        });
        performanceRow.add_child(performanceLabel);
        performanceRow.add_child(this._performanceButton);
        this._sidebar.add_child(performanceRow);
        this._runPerformance('status');

        // Desktop and appearance controls
        const settingsHeader = new St.Button({
            label: 'Desktop & Appearance  ▾',
            x_expand: true,
            style: 'padding: 9px 11px; text-align: left; color: #ffffff; background-color: rgba(255,255,255,0.09); border: 1px solid rgba(255,255,255,0.13); border-radius: 10px; font-weight: 700;',
        });
        const settingsBox = new St.BoxLayout({
            vertical: true,
            x_expand: true,
            style: 'padding: 10px; spacing: 8px; background-color: rgba(255,255,255,0.045); border-radius: 10px;',
        });
        settingsBox.hide();
        settingsHeader.connect('clicked', () => {
            if (settingsBox.visible) {
                settingsBox.hide();
                settingsHeader.set_label('Desktop & Appearance  ▾');
            } else {
                settingsBox.show();
                settingsHeader.set_label('Desktop & Appearance  ▴');
            }
        });
        this._sidebar.add_child(settingsHeader);
        this._sidebar.add_child(settingsBox);

        // Move the useful GNOME Appearance controls into Menus.
        settingsBox.add_child(new St.Label({
            text: 'APPEARANCE',
            style: 'font-size: 10px; font-weight: 700; color: #aeb6c5;',
        }));
        const appearanceSettings = new Gio.Settings({ schema_id: 'org.gnome.desktop.interface' });
        const backgroundSettings = new Gio.Settings({ schema_id: 'org.gnome.desktop.background' });
        const addCycleSetting = (title, key, choices, labels) => {
            const row = new St.BoxLayout({
                vertical: false, x_expand: true,
                style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
            });
            row.add_child(new St.Label({ text: title, x_expand: true, y_align: Clutter.ActorAlign.CENTER, style: 'font-size: 11px; color: #ffffff;' }));
            const button = new St.Button({ style: 'padding: 6px 8px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 7px; font-size: 10px;' });
            const refresh = () => {
                const value = appearanceSettings.get_string(key);
                const index = choices.indexOf(value);
                button.set_label(labels[index >= 0 ? index : 0] + '  ▾');
            };
            refresh();
            button.connect('clicked', () => {
                const current = appearanceSettings.get_string(key);
                const index = choices.indexOf(current);
                const next = choices[(index + 1) % choices.length];
                appearanceSettings.set_string(key, next);
                refresh();
                this._addLog(`${title} diubah: ${labels[choices.indexOf(next)]}`, 'SUCCESS');
            });
            row.add_child(button);
            settingsBox.add_child(row);
        };
        addCycleSetting('Style', 'color-scheme', ['default', 'prefer-dark', 'prefer-light'], ['System', 'Dark', 'Light']);
        addCycleSetting('Warna aksen', 'accent-color', ['blue', 'teal', 'green', 'yellow', 'orange', 'red', 'pink', 'purple', 'slate'], ['Blue', 'Teal', 'Green', 'Yellow', 'Orange', 'Red', 'Pink', 'Purple', 'Slate']);

        const wallpaperRow = new St.BoxLayout({
            vertical: false, x_expand: true,
            style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
        });
        wallpaperRow.add_child(new St.Label({ text: 'Wallpaper desktop', x_expand: true, y_align: Clutter.ActorAlign.CENTER, style: 'font-size: 11px; color: #ffffff;' }));
        const wallpaperButton = new St.Button({ label: 'Pilih file…', style: 'padding: 6px 8px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 7px; font-size: 10px;' });
        wallpaperButton.connect('clicked', () => {
            const connection = Gio.DBus.session;
            const options = new GLib.Variant('a{sv}', { modal: new GLib.Variant('b', true) });
            connection.call(
                'org.freedesktop.portal.Desktop',
                '/org/freedesktop/portal/desktop',
                'org.freedesktop.portal.FileChooser',
                'Open',
                new GLib.Variant('(ssa{sv})', ['', 'Pilih wallpaper desktop', { modal: new GLib.Variant('b', true) }]),
                new GLib.VariantType('(o)'),
                Gio.DBusCallFlags.NONE,
                -1,
                null,
                (bus, result) => {
                    try {
                        const reply = bus.call_finish(result);
                        const requestPath = reply.deep_unpack()[0];
                        const subscription = connection.signal_subscribe(
                            'org.freedesktop.portal.Desktop',
                            'org.freedesktop.portal.Request',
                            'Response',
                            requestPath,
                            null,
                            Gio.DBusSignalFlags.NONE,
                            (_conn, _sender, _path, _iface, _signal, parameters) => {
                                connection.signal_unsubscribe(subscription);
                                const [response, results] = parameters.deep_unpack();
                                if (response !== 0) return;
                                const uris = results.lookup_value('uris', new GLib.VariantType('as'))?.deep_unpack() ?? [];
                                if (!uris.length) return;
                                backgroundSettings.set_string('picture-uri', uris[0]);
                                backgroundSettings.set_string('picture-uri-dark', uris[0]);
                                this._addLog('Wallpaper desktop diperbarui', 'SUCCESS');
                            }
                        );
                    } catch (error) {
                        this._addLog('Pemilih wallpaper gagal: ' + error.message, 'ERROR');
                    }
                }
            );
        });
        wallpaperRow.add_child(wallpaperButton);
        settingsBox.add_child(wallpaperRow);

        settingsBox.add_child(new St.Label({
            text: 'DESKTOP SESSION',
            style: 'font-size: 10px; font-weight: 700; color: #aeb6c5;',
        }));
        settingsBox.add_child(new St.Label({
            text: '● GNOME  ·  sesi yang sedang berjalan',
            style: 'font-size: 12px; color: #8fe3a0;',
        }));
        settingsBox.add_child(new St.Label({
            text: '9 profil desktop sudah disiapkan di konfigurasi NixOS. Pilih profil di bawah, lalu tekan Apply Changes untuk memasangnya.',
            style: 'font-size: 10px; color: rgba(255,255,255,0.68);',
            y_expand: false,
        }));


        const activeInterface = new Gio.Settings({ schema_id: 'org.gnome.desktop.interface' });
        // Keep Menus independent from optional Blur my Shell schemas.
        const glassEnabled = false;
        this._draft = {
            desktop: 'gnome',
            gtk: activeInterface.get_string('gtk-theme') || 'WhiteSur-Dark',
            icon: activeInterface.get_string('icon-theme') || 'WhiteSur-dark',
            cursor: activeInterface.get_string('cursor-theme') || 'Bibata-Modern-Ice',
            glass: glassEnabled,
            designTheme: 'WhiteSur Glass',
            accent: 'Orange',
            buttonColor: 'Frosted grey',
            buttonShape: 'Rounded',
            buttonPlacement: 'Quick panel',
            menuPosition: 'Right',
            gdmWallpaper: 'Aurora dusk (demo)',
            gdmStyle: 'Glass login (demo)',
        };
        this._activeDraft = { ...this._draft };
        const profileRow = (title, key, choices) => {
            const row = new St.BoxLayout({
                vertical: false,
                x_expand: true,
                style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
            });
            row.add_child(new St.Label({
                text: title,
                x_expand: true,
                y_align: Clutter.ActorAlign.CENTER,
                style: 'font-size: 11px; color: #ffffff;',
            }));
            const choice = new St.Button({
                label: this._draft[key],
                style: 'padding: 6px 8px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 7px; font-size: 10px;',
            });
            choice.connect('clicked', () => {
                const index = choices.indexOf(this._draft[key]);
                this._draft[key] = choices[(index + 1) % choices.length];
                choice.set_label(this._draft[key]);
                this._addLog(`Draft ${title}: ${this._draft[key]}`, 'INFO');
            });
            row.add_child(choice);
            settingsBox.add_child(row);
            return choice;
        };

        settingsBox.add_child(new St.Label({
            text: 'PILIHAN DESKTOP (DRAFT)',
            style: 'font-size: 10px; font-weight: 700; color: #aeb6c5;',
        }));
        const desktopProfiles = [
            ['gnome', 'GNOME'],
            ['plasma', 'KDE Plasma 6'],
            ['hyprland', 'Hyprland (ML4W)'],
            ['xfce', 'XFCE'],
            ['cinnamon', 'Cinnamon'],
            ['mate', 'MATE'],
            ['budgie', 'Budgie'],
            ['lxde', 'LXDE'],
            ['lxqt', 'LXQt'],
        ];
        const desktopRow = new St.BoxLayout({
            vertical: false,
            x_expand: true,
            style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
        });
        desktopRow.add_child(new St.Label({
            text: 'Desktop Environment',
            x_expand: true,
            y_align: Clutter.ActorAlign.CENTER,
            style: 'font-size: 11px; color: #ffffff;',
        }));
        const desktopButton = new St.Button({
            label: 'GNOME  ▾',
            style: 'padding: 6px 8px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 7px; font-size: 10px;',
        });
        desktopButton.connect('clicked', () => {
            const index = desktopProfiles.findIndex(([id]) => id === this._draft.desktop);
            const next = desktopProfiles[(index + 1) % desktopProfiles.length];
            this._draft.desktop = next[0];
            desktopButton.set_label(`${next[1]}  ▾`);
            this._addLog(`Desktop profile dipilih: ${next[1]} (belum diterapkan)`, 'INFO');
        });
        desktopRow.add_child(desktopButton);
        settingsBox.add_child(desktopRow);
        this._desktopChoice = desktopButton;

        settingsBox.add_child(new St.Label({
            text: 'TEMA & EFEK (DRAFT)',
            style: 'font-size: 10px; font-weight: 700; color: #aeb6c5; padding-top: 4px;',
        }));
        this._gtkChoice = profileRow('GTK / Shell', 'gtk', ['WhiteSur-Dark']);
        this._iconChoice = profileRow('Ikon', 'icon', ['WhiteSur-dark', 'Papirus-Dark']);
        this._cursorChoice = profileRow('Kursor', 'cursor',
            ['Bibata-Modern-Ice', 'Bibata-Modern-Classic', 'Bibata-Original-Ice', 'WhiteSur-cursors']);

        const glassRow = new St.BoxLayout({
            vertical: false,
            x_expand: true,
            style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
        });
        glassRow.add_child(new St.Label({
            text: 'Glass / Blur my Shell',
            x_expand: true,
            y_align: Clutter.ActorAlign.CENTER,
            style: 'font-size: 11px; color: #ffffff;',
        }));
        const glassButton = new St.Button({
            reactive: true,
            can_focus: true,
            track_hover: false,
            style: 'padding: 0; border: none; background-color: transparent;',
        });
        glassButton.set_size(50, 30);
        const glassTrack = new St.Widget({ width: 48, height: 26 });
        const glassKnob = new St.Widget({
            width: 20, height: 20,
            style: 'background-color: #ffffff; border-radius: 10px;',
        });
        glassTrack.add_child(glassKnob);
        glassButton.set_child(glassTrack);
        const updateGlassDraft = () => {
            glassTrack.set_style(`background-color: ${this._draft.glass ? '#34c759' : '#55585f'}; border-radius: 13px;`);
            glassKnob.set_position(this._draft.glass ? 25 : 3, 3);
        };
        updateGlassDraft();
        glassButton.connect('clicked', () => {
            this._draft.glass = !this._draft.glass;
            updateGlassDraft();
            this._addLog(`Draft Glass: ${this._draft.glass ? 'ON' : 'OFF'} (belum diterapkan)`, 'INFO');
        });
        glassRow.add_child(glassButton);
        settingsBox.add_child(glassRow);

        // Design studio: selectable demo data until a real backend is added.
        settingsBox.add_child(new St.Label({
            text: 'MENU DESIGN STUDIO · PREVIEW / DUMMY DATA',
            style: 'font-size: 10px; font-weight: 700; color: #f2b36f; padding-top: 7px;',
        }));
        settingsBox.add_child(new St.Label({
            text: 'Pilihan di bagian ini disimpan sebagai draft tampilan saja. Belum mengubah GTK, GNOME Shell, GDM, atau konfigurasi NixOS.',
            style: 'font-size: 9px; color: rgba(255,255,255,0.58);',
        }));
        const designChoices = [
            ['designTheme', 'Tema visual', ['WhiteSur Glass', 'WhiteSur Dark', 'Colloid Dark (demo)', 'Orchis Dark (demo)', 'Fluent Dark (demo)']],
            ['accent', 'Warna aksen', ['Orange', 'Graphite', 'Blue', 'Purple', 'Green', 'Rose']],
            ['buttonColor', 'Warna tombol', ['Frosted grey', 'Charcoal', 'White glass', 'Transparent', 'Accent tint']],
            ['buttonShape', 'Bentuk tombol', ['Rounded', 'Pill', 'Soft square', 'Circle']],
            ['buttonPlacement', 'Posisi tombol', ['Quick panel', 'Sidebar', 'Top bar', 'Bottom dock']],
            ['menuPosition', 'Posisi menu', ['Right', 'Left', 'Center']],
            ['gdmWallpaper', 'Wallpaper GDM', ['Aurora dusk (demo)', 'Mountain night (demo)', 'Abstract orange (demo)', 'WhiteSur gradient (demo)', 'Custom image (future)']],
            ['gdmStyle', 'Gaya GDM', ['Glass login (demo)', 'Minimal dark (demo)', 'WhiteSur (demo)', 'Blurred wallpaper (demo)', 'Classic (demo)']],
        ];
        this._designChoices = {};
        for (const [key, title, choices] of designChoices) {
            const row = new St.BoxLayout({
                vertical: false,
                x_expand: true,
                style: 'padding: 7px 8px; spacing: 8px; background-color: rgba(255,255,255,0.07); border-radius: 9px;',
            });
            row.add_child(new St.Label({
                text: title,
                x_expand: true,
                y_align: Clutter.ActorAlign.CENTER,
                style: 'font-size: 10px; color: #ffffff;',
            }));
            const choice = new St.Button({
                label: this._draft[key],
                style: 'padding: 6px 7px; color: #ffffff; background-color: rgba(255,255,255,0.12); border-radius: 7px; font-size: 9px;',
            });
            choice.connect('clicked', () => {
                const index = choices.indexOf(this._draft[key]);
                this._draft[key] = choices[(index + 1) % choices.length];
                choice.set_label(this._draft[key]);
                this._addLog(`${title}: ${this._draft[key]} · demo draft`, 'INFO');
                const accents = { Orange: '#ff7400', Graphite: '#8d929b', Blue: '#4388dc', Purple: '#9a72d8', Green: '#42a878', Rose: '#d87591' };
                const surfaces = { 'Frosted grey': 'rgba(150,155,165,0.72)', Charcoal: '#30343b', 'White glass': 'rgba(245,247,250,0.88)', Transparent: 'rgba(255,255,255,0.08)', 'Accent tint': accents[this._draft.accent] };
                const radii = { Rounded: '10px', Pill: '24px', 'Soft square': '5px', Circle: '50px' };
                this._designPreview.set_style(`padding: 9px; border-radius: ${radii[this._draft.buttonShape]}; background-color: ${surfaces[this._draft.buttonColor]}; color: ${this._draft.buttonColor === 'White glass' ? '#252830' : '#ffffff'}; border: 1px solid ${accents[this._draft.accent]}; font-weight: 700;`);
                this._designPreview.set_label(`${this._draft.buttonPlacement} · ${this._draft.buttonShape}`);
            });
            row.add_child(choice);
            settingsBox.add_child(row);
            this._designChoices[key] = choice;
        }
        const preview = new St.BoxLayout({
            vertical: true,
            x_expand: true,
            style: 'padding: 10px; spacing: 7px; background-color: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12); border-radius: 10px;',
        });
        preview.add_child(new St.Label({ text: 'LIVE PREVIEW · DUMMY', style: 'font-size: 9px; color: rgba(255,255,255,0.6);' }));
        this._designPreview = new St.Button({
            label: 'Contoh tombol Menus',
            x_expand: true,
            style: 'padding: 9px; border-radius: 10px; background-color: #ff7400; color: #ffffff; font-weight: 700;',
        });
        preview.add_child(this._designPreview);
        preview.add_child(new St.Label({ text: 'GDM: Aurora dusk · Glass login · konsep visual saja', style: 'font-size: 9px; color: rgba(255,255,255,0.68);' }));
        settingsBox.add_child(preview);

        const actionRow = new St.BoxLayout({
            vertical: false,
            x_expand: true,
            style: 'spacing: 8px; padding-top: 5px;',
        });
        const applyButton = new St.Button({
            label: 'Apply Changes',
            x_expand: true,
            style: 'padding: 9px; color: #ffffff; background-color: rgba(52,199,89,0.28); border: 1px solid rgba(120,235,150,0.55); border-radius: 9px; font-weight: 700;',
        });
        applyButton.connect('clicked', () => {
            const args = [
                this._draft.desktop,
                this._draft.gtk,
                this._draft.icon,
                this._draft.cursor,
                this._draft.glass ? 'true' : 'false',
            ];
            const quoted = args.map(value => "'" + value.replace(/'/g, "'\\''") + "'").join(' ');
            const command = `cd /home/babeh/nix-config && ./scripts/menus-apply-desktop-settings ${quoted}`;
            this._addLog('Launching NixOS Apply workflow...', 'SYSTEM');
            this._runCommand('/run/current-system/sw/bin/kgx',
                ['--', 'bash', '-lc', command],
                () => this._addLog('Apply terminal closed', 'INFO'),
                () => this._addLog('Gagal membuka Apply terminal', 'ERROR'));
        });
        const cancelButton = new St.Button({
            label: 'Cancel',
            style: 'padding: 9px 12px; color: #ffffff; background-color: rgba(255,255,255,0.10); border-radius: 9px;',
        });
        cancelButton.connect('clicked', () => {
            this._draft = { ...this._activeDraft };
            for (const [button, key] of [
                [this._desktopChoice, 'desktop'],
                [this._gtkChoice, 'gtk'],
                [this._iconChoice, 'icon'],
                [this._cursorChoice, 'cursor'],
            ])
                button.set_label(key === 'desktop'
                    ? `${desktopProfiles.find(([id]) => id === this._draft.desktop)?.[1] || 'GNOME'}  ▾`
                    : this._draft[key]);
            for (const [key, button] of Object.entries(this._designChoices))
                button.set_label(this._draft[key]);
            this._designPreview.set_style('padding: 9px; border-radius: 10px; background-color: #ff7400; color: #ffffff; font-weight: 700;');
            updateGlassDraft();
            this._addLog('Draft changes cancelled', 'INFO');
        });
        actionRow.add_child(applyButton);
        actionRow.add_child(cancelButton);
        settingsBox.add_child(actionRow);

        settingsBox.add_child(new St.Label({
            text: 'Apply menerapkan desktop, GTK, ikon, kursor, dan Glass yang sudah didukung. Design Studio masih dummy/preview. Cancel mengembalikan seluruh draft.',
            style: 'font-size: 9px; color: rgba(255,255,255,0.58);',
        }));

        settingsBox.add_child(new St.Label({
            text: 'TEMA AKTIF',
            style: 'font-size: 10px; font-weight: 700; color: #aeb6c5; padding-top: 4px;',
        }));
        const interfaceSettings = new Gio.Settings({ schema_id: 'org.gnome.desktop.interface' });
        const shellThemeSettings = new Gio.Settings({ schema_id: 'org.gnome.shell.extensions.user-theme' });
        const themeInfo = [
            ['GTK', interfaceSettings.get_string('gtk-theme')],
            ['Shell', shellThemeSettings.get_string('name')],
            ['Ikon', interfaceSettings.get_string('icon-theme')],
            ['Kursor', interfaceSettings.get_string('cursor-theme')],
        ];
        for (const [kind, value] of themeInfo) {
            settingsBox.add_child(new St.Label({
                text: `${kind}: ${value || 'Default'}`,
                style: 'font-size: 10px; color: rgba(255,255,255,0.78);',
            }));
        }

        const blurPrefs = new St.Button({
            label: 'Pengaturan Glass / Blur',
            x_expand: true,
            style: 'padding: 7px 9px; color: #ffffff; background-color: rgba(255,255,255,0.10); border-radius: 8px; font-size: 11px;',
        });
        blurPrefs.connect('clicked', () => this._runCommand(
            '/run/current-system/sw/bin/gnome-extensions',
            ['prefs', 'blur-my-shell@aunetx'],
            () => this._addLog('Membuka pengaturan Blur my Shell', 'INFO'),
            () => this._addLog('Tidak dapat membuka pengaturan Blur my Shell', 'ERROR')));
        settingsBox.add_child(blurPrefs);

        const themePrefs = new St.Button({
            label: 'Pengaturan User Theme',
            x_expand: true,
            style: 'padding: 7px 9px; color: #ffffff; background-color: rgba(255,255,255,0.10); border-radius: 8px; font-size: 11px;',
        });
        themePrefs.connect('clicked', () => this._runCommand(
            '/run/current-system/sw/bin/gnome-extensions',
            ['prefs', 'user-theme@gnome-shell-extensions.gcampax.github.com'],
            () => this._addLog('Membuka pengaturan User Theme', 'INFO'),
            () => this._addLog('Tidak dapat membuka pengaturan User Theme', 'ERROR')));
        settingsBox.add_child(themePrefs);

        const logHeader = new St.BoxLayout({ vertical: false, x_expand: true });
        logHeader.add_child(new St.Label({
            text: 'Terminal Log',
            x_expand: true,
            style: 'font-size: 13px; font-weight: 700; color: #ffffff;',
        }));
        const clearLog = new St.Button({
            label: 'Clear',
            style: 'padding: 3px 9px; color: #c7cbd3; background-color: rgba(255,255,255,0.10); border-radius: 7px;',
        });
        clearLog.connect('clicked', () => {
            this._logLines = [];
            this._refreshLog();
            this._addLog('Log cleared', 'INFO');
        });
        logHeader.add_child(clearLog);
        this._sidebar.add_child(new St.Widget({
            style: 'height: 1px; background-color: rgba(255,255,255,0.16);',
        }));
        this._sidebar.add_child(logHeader);
        const logFrame = new St.BoxLayout({
            vertical: true,
            x_expand: true,
            style: 'padding: 9px; spacing: 4px; background-color: rgba(0,0,0,0.35); border: 1px solid rgba(255,255,255,0.10); border-radius: 9px;',
        });
        this._logLabel = new St.Label({
            text: '',
            x_expand: true,
            y_expand: true,
            style: 'font-family: monospace; font-size: 10px; color: #8fe3a0;',
        });
        this._logLabel.clutter_text.set_line_wrap(true);
        logFrame.add_child(this._logLabel);
        this._sidebar.add_child(logFrame);
        this._logLines = [];
        this._addLog('Menus initialized', 'INFO');
        this._addLog('Waiting for toggle events...', 'SYSTEM');

        Main.layoutManager.addChrome(this._sidebar, {
            affectsStruts: false,
            trackFullscreen: false,
        });
        this._sidebar.hide();

        this._button.connect('button-press-event', () => {
            this._toggleSidebar();
            return Clutter.EVENT_STOP;
        });
        Main.panel.addToStatusArea('menus-panel-recovered', this._button, 0, 'right');
        this._positionSidebar();
        this._sizeChangedId = global.stage.connect('notify::width', () => this._positionSidebar());
    }

    _runCommand(command, args, onSuccess, onFailure) {
        try {
            const process = Gio.Subprocess.new([command, ...args], Gio.SubprocessFlags.NONE);
            process.wait_check_async(null, (proc, result) => {
                try {
                    proc.wait_check_finish(result);
                    onSuccess?.();
                } catch (error) {
                    logError(error, 'Menus command failed');
                    onFailure?.();
                }
            });
        } catch (error) {
            logError(error, 'Menus could not start command');
            onFailure?.();
        }
    }

    _addLog(message, level = 'INFO') {
        if (!this._logLines)
            this._logLines = [];
        const time = new Date().toLocaleTimeString('en-GB', { hour12: false });
        this._logLines.push(`${time} [${level}] ${message}`);
        if (this._logLines.length > 30)
            this._logLines.shift();
        this._refreshLog();
    }

    _refreshLog() {
        if (this._logLabel)
            this._logLabel.set_text(this._logLines.join('\n'));
    }

    _positionSidebar() {
        if (!this._sidebar)
            return;
        this._sidebar.set_width(320);
        this._sidebar.set_position(
            Math.max(8, global.stage.width - 332),
            Main.panel.height + 10
        );
    }

    _toggleSidebar() {
        if (!this._sidebar)
            return;
        if (this._sidebar.visible) {
            this._sidebar.hide();
        } else {
            this._positionSidebar();
            this._sidebar.show();
            this._sidebar.raise_top();
        }
    }

    disable() {
        if (this._sizeChangedId)
            global.stage.disconnect(this._sizeChangedId);
        this._sizeChangedId = null;
        if (this._sidebar) {
            Main.layoutManager.removeChrome(this._sidebar);
            this._sidebar.destroy();
            this._sidebar = null;
        }
        this._toggleStates = [];
        this._button?.destroy();
        this._button = null;
    }
}
