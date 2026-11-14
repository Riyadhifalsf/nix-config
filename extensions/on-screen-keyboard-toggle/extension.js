import Gio from 'gi://Gio';
import GObject from 'gi://GObject';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as QuickSettings from 'resource:///org/gnome/shell/ui/quickSettings.js';

const SETTINGS_SCHEMA = 'org.gnome.desktop.a11y.applications';
const SETTINGS_KEY = 'screen-keyboard-enabled';

const OnScreenKeyboardIndicator = GObject.registerClass(
class OnScreenKeyboardIndicator extends QuickSettings.SystemIndicator {
    constructor() {
        super();

        this._settings = new Gio.Settings({ schema_id: SETTINGS_SCHEMA });
        this._toggle = new QuickSettings.QuickToggle({
            title: 'On-Screen Keyboard',
            iconName: 'input-keyboard-symbolic',
            toggleMode: true,
        });

        this._toggle.checked = this._settings.get_boolean(SETTINGS_KEY);
        this._settingsChangedId = this._settings.connect(
            `changed::${SETTINGS_KEY}`,
            () => this._syncState()
        );
        this._toggle.connect('clicked', () => {
            this._settings.set_boolean(SETTINGS_KEY, this._toggle.checked);
            this._syncState();
        });

        this.quickSettingsItems.push(this._toggle);
    }

    _syncState() {
        this._toggle.checked = this._settings.get_boolean(SETTINGS_KEY);
    }

    destroy() {
        if (this._settingsChangedId) {
            this._settings.disconnect(this._settingsChangedId);
            this._settingsChangedId = 0;
        }
        this._settings = null;
        super.destroy();
    }
});

export default class OnScreenKeyboardToggleExtension extends Extension {
    enable() {
        this._indicator = new OnScreenKeyboardIndicator();
        Main.panel.statusArea.quickSettings.addExternalIndicator(this._indicator);
    }

    disable() {
        this._indicator?.destroy();
        this._indicator = null;
    }
}
