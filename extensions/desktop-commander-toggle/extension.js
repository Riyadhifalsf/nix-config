import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GObject from 'gi://GObject';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

const LAUNCHER = '/home/babeh/.local/bin/start-desktop-commander-remote';
const STOPPED_MESSAGE_DURATION_MS = 1800;

const DesktopCommanderIndicator = GObject.registerClass(
class DesktopCommanderIndicator extends QuickSettings.SystemIndicator {
    constructor() {
        super();

        this._requestId = 0;
        this._statusTimeoutId = 0;

        this._button = new QuickSettings.QuickToggle({
            title: 'Desktop Commander',
            subtitle: '',
            iconName: 'applications-engineering-symbolic',
            toggleMode: true,
        });

        this._button.connect('clicked', () => {
            const action = this._button.checked ? 'start' : 'stop';
            this._run(action);
        });

        this.quickSettingsItems.push(this._button);

        // Initial validation is silent when the service is stopped.
        this._run('status');
    }

    _setStatus(status) {
        this._button.subtitle = status;
    }

    _clearStatusTimeout() {
        if (this._statusTimeoutId) {
            GLib.source_remove(this._statusTimeoutId);
            this._statusTimeoutId = 0;
        }
    }

    _showStoppedBriefly() {
        this._clearStatusTimeout();
        this._setStatus('Stopped');

        this._statusTimeoutId = GLib.timeout_add(
            GLib.PRIORITY_DEFAULT,
            STOPPED_MESSAGE_DURATION_MS,
            () => {
                this._statusTimeoutId = 0;
                this._setStatus('');
                return GLib.SOURCE_REMOVE;
            }
        );
    }

    _run(action) {
        const requestId = ++this._requestId;
        this._clearStatusTimeout();

        if (action === 'start')
            this._setStatus('Starting…');
        else if (action === 'stop')
            this._setStatus('Stopping…');

        try {
            const process = Gio.Subprocess.new(
                [LAUNCHER, action],
                Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE
            );

            process.communicate_utf8_async(null, null, (proc, result) => {
                if (requestId !== this._requestId)
                    return;

                try {
                    const [ok, stdout, stderr] = proc.communicate_utf8_finish(result);
                    const state = (stdout || '').trim().split('\n').pop();

                    if (state === 'managed' || state === 'external') {
                        this._button.checked = true;
                        this._setStatus('Running');
                    } else if (state === 'stopped') {
                        this._button.checked = false;

                        if (action === 'stop')
                            this._showStoppedBriefly();
                        else
                            this._setStatus('');
                    } else {
                        this._button.checked = false;
                        this._setStatus(state === 'failed' || !ok
                            ? 'Failed to start'
                            : '');
                    }

                    if (!ok && stderr)
                        console.error(`Desktop Commander: ${stderr}`);
                } catch (error) {
                    this._button.checked = false;
                    this._setStatus('Failed to start');
                    logError(error, 'Desktop Commander status');
                }
            });
        } catch (error) {
            this._button.checked = false;
            this._setStatus('Failed to start');
            logError(error, 'Desktop Commander control');
        }
    }

    destroy() {
        this._requestId++;
        this._clearStatusTimeout();
        super.destroy();
    }
});

export default class DesktopCommanderToggleExtension extends Extension {
    enable() {
        const quickSettings = Main.panel.statusArea.quickSettings;

        // GNOME can re-enable an extension during a shell rebuild while an
        // earlier indicator is still attached. Keep exactly one instance.
        if (quickSettings._babehDesktopCommanderIndicator)
            return;

        this._indicator = new DesktopCommanderIndicator();
        quickSettings._babehDesktopCommanderIndicator = this._indicator;
        quickSettings.addExternalIndicator(this._indicator);
    }

    disable() {
        const quickSettings = Main.panel.statusArea.quickSettings;

        if (quickSettings._babehDesktopCommanderIndicator === this._indicator)
            delete quickSettings._babehDesktopCommanderIndicator;

        this._indicator?.destroy();
        this._indicator = null;
    }
}
