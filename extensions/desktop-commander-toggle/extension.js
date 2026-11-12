import Gio from 'gi://Gio';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

class DesktopCommanderIndicator extends QuickSettings.SystemIndicator {
    constructor() {
        super();

        const button = new QuickSettings.QuickToggle({
            title: 'Desktop Commander',
            subtitle: 'Jalankan di latar belakang',
            iconName: 'applications-system-symbolic',
            toggleMode: false,
        });

        button.connect('clicked', () => {
            try {
                Gio.Subprocess.new(
                    ['/home/babeh/.local/bin/start-desktop-commander-remote'],
                    Gio.SubprocessFlags.NONE
                );
            } catch (error) {
                logError(error, 'Gagal menjalankan Desktop Commander');
            }
        });

        this.quickSettingsItems.push(button);
    }
}

export default class DesktopCommanderToggleExtension extends Extension {
    enable() {
        this._indicator = new DesktopCommanderIndicator();
        Main.panel.statusArea.quickSettings.addExternalIndicator(this._indicator);
    }

    disable() {
        this._indicator?.destroy();
        this._indicator = null;
    }
}
