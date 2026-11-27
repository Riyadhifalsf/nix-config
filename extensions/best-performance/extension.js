import Gio from 'gi://Gio';
import GObject from 'gi://GObject';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

const COMMAND = '/home/babeh/.local/bin/babeh-performance-mode';

const BestPerformanceIndicator = GObject.registerClass(
class BestPerformanceIndicator extends QuickSettings.SystemIndicator {
    constructor() {
        super();
        this._requestId = 0;
        this._toggle = new QuickSettings.QuickToggle({
            title: 'Best Performance',
            subtitle: '',
            iconName: 'speedometer-symbolic',
            toggleMode: true,
        });
        this._toggle.connect('clicked', () => {
            this._run(this._toggle.checked ? 'start' : 'stop');
        });
        this.quickSettingsItems.push(this._toggle);
        this._run('status');
    }

    _run(action) {
        const requestId = ++this._requestId;
        this._toggle.subtitle = action === 'start' ? 'Activating…' : action === 'stop' ? 'Restoring…' : '';
        try {
            const process = Gio.Subprocess.new(
                [COMMAND, action],
                Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE
            );
            process.communicate_utf8_async(null, null, (proc, result) => {
                if (requestId !== this._requestId)
                    return;
                try {
                    const [ok, stdout, stderr] = proc.communicate_utf8_finish(result);
                    const state = (stdout || '').trim().split('\n').pop();
                    if (!ok || !['active', 'inactive'].includes(state)) {
                        this._toggle.checked = action === 'stop';
                        this._toggle.subtitle = 'Could not change mode';
                        if (stderr) console.error(`Best Performance: ${stderr}`);
                        return;
                    }
                    this._toggle.checked = state === 'active';
                    this._toggle.subtitle = '';
                } catch (error) {
                    this._toggle.subtitle = 'Could not change mode';
                    logError(error, 'Best Performance status');
                }
            });
        } catch (error) {
            this._toggle.subtitle = 'Could not start';
            logError(error, 'Best Performance control');
        }
    }

    destroy() {
        this._requestId++;
        super.destroy();
    }
});

export default class BestPerformanceExtension extends Extension {
    enable() {
        this._indicator = new BestPerformanceIndicator();
        Main.panel.statusArea.quickSettings.addExternalIndicator(this._indicator);
    }

    disable() {
        this._indicator?.destroy();
        this._indicator = null;
    }
}
