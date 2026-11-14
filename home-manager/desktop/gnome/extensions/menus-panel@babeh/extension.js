import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import St from 'gi://St';
import Clutter from 'gi://Clutter';

export default class MenusPanelExtension extends Extension {
    enable() {
        this._button = new PanelMenu.Button(0.0, 'Menus', false);
        this._button.add_child(new St.Label({
            text: 'Menus',
            y_align: Clutter.ActorAlign.CENTER,
            style: 'font-weight: 600; padding: 0 8px;',
        }));

        // A lightweight right-side panel, opened from the top-bar text.
        this._sidebar = new St.BoxLayout({
            vertical: true,
            style: [
                'width: 310px;',
                'padding: 18px;',
                'spacing: 12px;',
                'background-color: rgba(35, 39, 48, 0.88);',
                'border: 1px solid rgba(255, 255, 255, 0.16);',
                'border-radius: 18px;',
            ].join(' '),
        });

        const heading = new St.Label({
            text: 'Menus',
            style: 'font-size: 19px; font-weight: 700; color: rgba(255,255,255,0.96); padding: 2px 2px 8px 2px;',
        });
        this._sidebar.add_child(heading);

        const description = new St.Label({
            text: 'Quick toggles',
            style: 'font-size: 12px; color: rgba(255,255,255,0.58); padding: 0 2px 4px 2px;',
        });
        this._sidebar.add_child(description);

        const toggles = [
            ['Wi-Fi', false],
            ['Bluetooth', true],
            ['Do Not Disturb', false],
            ['Night Light', true],
            ['Battery Saver', false],
            ['Airplane Mode', false],
        ];

        this._switches = [];
        for (const [name, initialState] of toggles) {
            const row = new St.BoxLayout({
                vertical: false,
                x_expand: true,
                y_align: Clutter.ActorAlign.CENTER,
                style: 'padding: 9px 10px; spacing: 12px; background-color: rgba(255,255,255,0.075); border: 1px solid rgba(255,255,255,0.07); border-radius: 12px;',
            });
            const label = new St.Label({
                text: name,
                x_expand: true,
                y_align: Clutter.ActorAlign.CENTER,
                style: 'font-size: 13px; color: rgba(255,255,255,0.92);',
            });
            const toggle = new St.Switch({
                state: initialState,
                y_align: Clutter.ActorAlign.CENTER,
            });
            row.add_child(label);
            row.add_child(toggle);
            this._sidebar.add_child(row);
            this._switches.push(toggle);
        }

        Main.layoutManager.addChrome(this._sidebar, {
            affectsStruts: false,
            trackFullscreen: false,
        });
        this._sidebar.hide();

        // Intercept the panel button so it opens our sidebar, not a blank popup.
        this._button.connect('button-press-event', () => {
            this._toggleSidebar();
            return Clutter.EVENT_STOP;
        });
        this._button.connect('key-press-event', (_actor, event) => {
            if (event.get_key_symbol() === Clutter.KEY_Return ||
                event.get_key_symbol() === Clutter.KEY_space) {
                this._toggleSidebar();
                return Clutter.EVENT_STOP;
            }
            return Clutter.EVENT_PROPAGATE;
        });

        Main.panel.addToStatusArea('menus-panel', this._button, 0, 'right');
        this._positionSidebar();
        this._sizeChangedId = global.stage.connect('notify::width', () => this._positionSidebar());
    }

    _positionSidebar() {
        if (!this._sidebar)
            return;
        const width = this._sidebar.get_width() || 310;
        const x = Math.max(12, global.stage.width - width - 12);
        this._sidebar.set_position(x, Main.panel.height + 10);
    }

    _toggleSidebar() {
        if (this._sidebar.visible)
            this._sidebar.hide();
        else {
            this._positionSidebar();
            this._sidebar.show();
            this._sidebar.grab_key_focus();
        }
    }

    disable() {
        if (this._sizeChangedId) {
            global.stage.disconnect(this._sizeChangedId);
            this._sizeChangedId = null;
        }
        if (this._sidebar) {
            Main.layoutManager.removeChrome(this._sidebar);
            this._sidebar.destroy();
            this._sidebar = null;
        }
        this._switches = [];
        this._button?.destroy();
        this._button = null;
    }
}
