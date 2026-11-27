import GLib from 'gi://GLib';
import St from 'gi://St';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';

export default class YouTubeAmbientExtension extends Extension {
    enable() {
        this._colorFile = GLib.build_filenamev([GLib.get_home_dir(), '.cache', 'youtube-ambient', 'color.json']);
        this._lastColor = null;
        this._timer = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 450, () => {
            this._updateColor();
            return GLib.SOURCE_CONTINUE;
        });
    }

    _updateColor() {
        try {
            const [ok, bytes] = GLib.file_get_contents(this._colorFile);
            if (!ok) return;
            const data = JSON.parse(new TextDecoder().decode(bytes));
            const color = data.color;
            if (!/^#[0-9a-f]{6}$/.test(color) || color === this._lastColor) return;
            this._lastColor = color;
            const rgb = [1, 3, 5].map(i => parseInt(color.slice(i, i + 2), 16));
            const rgba = `rgba(${rgb[0]}, ${rgb[1]}, ${rgb[2]}, 0.30)`;
            const border = `rgba(${rgb[0]}, ${rgb[1]}, ${rgb[2]}, 0.72)`;
            Main.panel.set_style(`background-color: ${rgba}; border-bottom: 1px solid ${border}; transition: background-color 500ms ease;`);
            const dash = Main.overview?.dash?.actor;
            if (dash) dash.set_style(`background-color: ${rgba}; border: 1px solid ${border}; border-radius: 18px; transition: background-color 500ms ease;`);
        } catch (_) {
            // No active YouTube color yet; leave the desktop's normal theme intact.
        }
    }

    disable() {
        if (this._timer) GLib.source_remove(this._timer);
        this._timer = null;
        Main.panel.set_style(null);
        const dash = Main.overview?.dash?.actor;
        if (dash) dash.set_style(null);
    }
}
