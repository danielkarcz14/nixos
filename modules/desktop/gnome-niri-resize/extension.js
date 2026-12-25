import Clutter from 'gi://Clutter';
import Meta from 'gi://Meta';
import Shell from 'gi://Shell';
import St from 'gi://St';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

// Same presets as niri's preset-column-widths.
const WIDTHS = [1 / 3, 1 / 2, 2 / 3];
// Same duration and curve as GNOME's own window size animations.
const ANIMATION_TIME = 250;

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

        // Unmaximizing already plays GNOME's own animation.
        if (win.is_maximized()) {
            win.unmaximize();
            win.move_resize_frame(true, x, area.y, width, area.height);
            return;
        }

        this._animatedResize(win, frame, x, area.y, width, area.height);
    }

    // GNOME doesn't animate plain resizes, so morph a snapshot of the window
    // from the old to the new geometry while the real window is hidden.
    _animatedResize(win, frame, x, y, width, height) {
        const actor = win.get_compositor_private();
        let content = null;
        if (actor && St.Settings.get().enable_animations) {
            try {
                content = actor.paint_to_content(null);
            } catch (e) {
                content = null;
            }
        }

        if (!content) {
            win.move_resize_frame(true, x, y, width, height);
            return;
        }

        // The actor includes client-side shadows around the frame.
        const left = frame.x - actor.x;
        const top = frame.y - actor.y;
        const right = actor.width - frame.width - left;
        const bottom = actor.height - frame.height - top;

        const snapshot = new Clutter.Actor({
            content,
            x: actor.x,
            y: actor.y,
            width: actor.width,
            height: actor.height,
        });
        global.window_group.insert_child_above(snapshot, actor);
        actor.opacity = 0;

        win.move_resize_frame(true, x, y, width, height);

        snapshot.ease({
            x: x - left,
            y: y - top,
            width: width + left + right,
            height: height + top + bottom,
            duration: ANIMATION_TIME,
            mode: Clutter.AnimationMode.EASE_OUT_QUAD,
            onStopped: () => {
                snapshot.destroy();
                // The window may have been closed during the animation.
                if (win.get_compositor_private())
                    actor.opacity = 255;
            },
        });
    }
}
