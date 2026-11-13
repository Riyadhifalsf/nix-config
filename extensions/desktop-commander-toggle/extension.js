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

    _run(action) {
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
                    } else {
                        this._button.checked = false;
                    }

                    if (!ok && stderr)
                        console.error(`Desktop Commander: ${stderr}`);
                } catch (error) {
                    logError(error, 'Desktop Commander status');
                }
            });
        } catch (error) {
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
