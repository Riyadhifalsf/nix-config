import { Extension } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';

export default class LazyWorkspacesExtension extends Extension {
    enable() {
        this._settings = this.getSettings();
        for (let index = 4; index <= 10; index++) {
            const key = `switch-to-workspace-${index}`;
            Main.wm.addKeybinding(
                key,
                this._settings,
                Meta.KeyBindingFlags.NONE,
                Shell.ActionMode.NORMAL,
                () => this._activateWorkspace(index)
            );
        }
    }

    _activateWorkspace(index) {
        const manager = global.workspace_manager;
        const timestamp = global.get_current_time();
        while (manager.get_n_workspaces() < index)
            manager.append_new_workspace(false, timestamp);

        const workspace = manager.get_workspace_by_index(index - 1);
        if (workspace)
            workspace.activate(timestamp);
    }

    disable() {
        for (let index = 4; index <= 10; index++)
            Main.wm.removeKeybinding(`switch-to-workspace-${index}`);
        this._settings = null;
    }
}
