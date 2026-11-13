import Gio from 'gi://Gio';
import GObject from 'gi://GObject';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

const LAUNCHER = '/home/babeh/.local/bin/start-desktop-commander-remote';

const DesktopCommanderIndicator = GObject.registerClass(
class DesktopCommanderIndicator extends QuickSettings.SystemIndicator {
    constructor() {
        super();

        this._button = new QuickSettings.QuickToggle({
            title: 'Desktop Commander',
            subtitle: 'Memeriksa status…',
            iconName: 'applications-engineering-symbolic',
            toggleMode: true,
        });

        this._button.connect('clicked', () => {
            const action = this._button.checked ? 'start' : 'stop';
            this._run(action);
        });

        this.quickSettingsItems.push(this._button);
        this._run('status');
    }

    _setStatus(status) {
        // QuickToggle exposes subtitle as a public property in GNOME Shell 47.
        this._button.subtitle = status;
    }

    _run(action) {
        if (action === 'start')
            this._setStatus('Loading Desktop Commander…');
        else if (action === 'stop')
            this._setStatus('Menghentikan Desktop Commander…');
        else
            this._setStatus('Memeriksa status…');

        try {
            const process = Gio.Subprocess.new(
                [LAUNCHER, action],
                Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE
            );

            process.communicate_utf8_async(null, null, (proc, result) => {
                try {
                    const [ok, stdout, stderr] = proc.communicate_utf8_finish(result);
                    const state = (stdout || '').trim().split('\n').pop();

                    if (state === 'managed' || state === 'external') {
                        this._button.checked = true;
                        this._setStatus('Desktop Commander aktif');
                    } else {
                        this._button.checked = false;
                        this._setStatus(state === 'failed' || !ok
                            ? 'Gagal memulai Desktop Commander'
                            : 'Desktop Commander nonaktif');
                    }

                    if (!ok && stderr)
                        console.error(`Desktop Commander: ${stderr}`);
                } catch (error) {
                    this._button.checked = false;
                    this._setStatus('Gagal memulai Desktop Commander');
                    logError(error, 'Desktop Commander status');
                }
            });
        } catch (error) {
            this._button.checked = false;
            this._setStatus('Gagal memulai Desktop Commander');
            logError(error, 'Desktop Commander control');
        }
    }
});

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
