import Meta from 'gi://Meta';
import Shell from 'gi://Shell';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

// Same presets as niri's preset-column-widths.
const WIDTHS = [1 / 3, 1 / 2, 2 / 3];

export default class NiriResize extends Extension {
    enable() {
        Main.wm.addKeybinding('cycle-width', this.getSettings(),
            Meta.KeyBindingFlags.NONE, Shell.ActionMode.NORMAL,
            () => this._cycleWidth());
    }

    disable() {
        Main.wm.removeKeybinding('cycle-width');
    }

    _cycleWidth() {
        const win = global.display.get_focus_window();
        if (!win || win.get_window_type() !== Meta.WindowType.NORMAL || win.is_fullscreen())
            return;

        const area = win.get_work_area_current_monitor();
        const frame = win.get_frame_rect();
        const current = frame.width / area.width;
        const next = WIDTHS.find(w => w > current + 0.02) ?? WIDTHS[0];
        const width = Math.round(area.width * next);
        // Keep the window where it is horizontally, but on screen.
        const x = Math.min(Math.max(frame.x, area.x), area.x + area.width - width);

        if (win.is_maximized())
            win.unmaximize();
        win.move_resize_frame(true, x, area.y, width, area.height);
    }
}
