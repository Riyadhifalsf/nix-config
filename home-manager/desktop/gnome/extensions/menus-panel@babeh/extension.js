import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';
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

        this._button.menu.addMenuItem(new PopupMenu.PopupMenuItem('Menus', {
            reactive: false,
            can_focus: false,
        }));
        this._button.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
        this._button.menu.addMenuItem(new PopupMenu.PopupMenuItem('Sidebar menu coming soon'));

        // Place the text-only launcher immediately before Quick Settings.
        Main.panel.addToStatusArea('menus-panel', this._button, 0, 'right');
    }

    disable() {
        this._button?.destroy();
        this._button = null;
    }
}
