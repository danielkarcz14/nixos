{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.xserver.enable = true;

    # GDM: GNOME's lock screen authenticates through it, and it starts niri too.
    services.displayManager.gdm.enable = true;

    # Also enables xdg.portal (gnome + gtk), gnome-keyring and sets niri as
    # the default session.
    programs.niri.enable = true;

    home-manager.users.daniel = {
      # GTK look for niri only. dconf is shared with GNOME, so these are set
      # when niri starts (and GNOME puts its defaults back, see gnome.nix).
      systemd.user.services.niri-gtk-settings = {
        Unit = {
          Description = "Apply GTK icon, font and cursor settings for niri";
          After = ["niri.service"];
          PartOf = ["niri.service"];
        };
        Service = {
          Type = "oneshot";
          ExecStart = toString (pkgs.writeShellScript "niri-gtk-settings" ''
            gs="${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface"
            $gs icon-theme 'Papirus-Dark'
            $gs font-name 'Inter 10'
            $gs cursor-theme 'catppuccin-mocha-dark-cursors'
            $gs cursor-size 24
            ${pkgs.systemd}/bin/systemctl --user set-environment \
              XCURSOR_THEME=catppuccin-mocha-dark-cursors XCURSOR_SIZE=24
          '');
        };
        Install.WantedBy = ["niri.service"];
      };

      wayland.windowManager.niri = {
        enable = true;
        package = null;
        systemd.enable = false;
        portalPackage = null;
        xwaylandSatellitePackage = null;

        settings = {
          prefer-no-csd = {};

          # Electron apps native on Wayland in niri only: GNOME doesn't draw
          # titlebars for them, so there they'd get an ugly fallback frame.
          environment.NIXOS_OZONE_WL = "1";

          input = {
            keyboard.xkb = {
              layout = "us,cz";
              variant = ",qwerty";
              options = "grp:alt_shift_toggle";
            };
            touchpad = {
              tap = {};
              natural-scroll = {};
            };
            mouse = {};
          };

          layout = {
            gaps = 0;
            center-focused-column = "never";
            preset-column-widths._children = [
              {proportion = 0.33333;}
              {proportion = 0.5;}
              {proportion = 0.66667;}
            ];
            default-column-width.proportion = 0.5;
            border.off = {};
            focus-ring.off = {};
          };

          window-rule = {
            match._props.is-focused = false;
            opacity = 0.85;
          };

          cursor = {
            xcursor-theme = "catppuccin-mocha-dark-cursors";
            xcursor-size = 24;
          };

          binds = {
            "Mod+Shift+Slash".show-hotkey-overlay = {};
            "Mod+T".spawn = ["ghostty"];
            "Mod+D".spawn = ["noctalia" "msg" "panel-toggle" "launcher"];
            "Mod+Q".close-window = {};
            "Mod+Shift+E".quit = {};
            "Mod+Shift+P".power-off-monitors = {};
            "Mod+Escape".spawn = ["noctalia" "msg" "session" "lock"];

            "Print".spawn = ["noctalia" "msg" "screenshot-region"];
            "Ctrl+Print".spawn = ["noctalia" "msg" "screenshot-fullscreen"];

            "Mod+Left".focus-column-left = {};
            "Mod+Right".focus-column-right = {};
            "Mod+Up".focus-window-up = {};
            "Mod+Down".focus-window-down = {};
            "Mod+H".focus-column-left = {};
            "Mod+L".focus-column-right = {};
            "Mod+K".focus-window-up = {};
            "Mod+J".focus-window-down = {};

            "Mod+Shift+Left".move-column-left = {};
            "Mod+Shift+Right".move-column-right = {};
            "Mod+Shift+Up".move-window-up = {};
            "Mod+Shift+Down".move-window-down = {};
            "Mod+Shift+H".move-column-left = {};
            "Mod+Shift+L".move-column-right = {};
            "Mod+Shift+K".move-window-up = {};
            "Mod+Shift+J".move-window-down = {};

            # Monitors: each one has its own workspaces and column strip.
            "Mod+Ctrl+Left".focus-monitor-left = {};
            "Mod+Ctrl+Right".focus-monitor-right = {};
            "Mod+Ctrl+H".focus-monitor-left = {};
            "Mod+Ctrl+Shift+Left".move-column-to-monitor-left = {};
            "Mod+Ctrl+Shift+Right".move-column-to-monitor-right = {};
            "Mod+Ctrl+Shift+H".move-column-to-monitor-left = {};
            "Mod+Ctrl+Shift+L".move-column-to-monitor-right = {};
            "Mod+Shift+Alt+Left".move-workspace-to-monitor-left = {};
            "Mod+Shift+Alt+Right".move-workspace-to-monitor-right = {};

            "Mod+U".focus-workspace-down = {};
            "Mod+I".focus-workspace-up = {};
            "Mod+Ctrl+U".move-column-to-workspace-down = {};
            "Mod+Ctrl+I".move-column-to-workspace-up = {};

            "Mod+1".focus-workspace = 1;
            "Mod+2".focus-workspace = 2;
            "Mod+3".focus-workspace = 3;
            "Mod+4".focus-workspace = 4;
            "Mod+5".focus-workspace = 5;
            "Mod+6".focus-workspace = 6;
            "Mod+7".focus-workspace = 7;
            "Mod+8".focus-workspace = 8;
            "Mod+9".focus-workspace = 9;
            "Mod+Shift+1".move-column-to-workspace = 1;
            "Mod+Shift+2".move-column-to-workspace = 2;
            "Mod+Shift+3".move-column-to-workspace = 3;
            "Mod+Shift+4".move-column-to-workspace = 4;
            "Mod+Shift+5".move-column-to-workspace = 5;
            "Mod+Shift+6".move-column-to-workspace = 6;
            "Mod+Shift+7".move-column-to-workspace = 7;
            "Mod+Shift+8".move-column-to-workspace = 8;
            "Mod+Shift+9".move-column-to-workspace = 9;

            "Mod+R".switch-preset-column-width = {};
            "Mod+F".maximize-column = {};
            "Mod+Shift+F".fullscreen-window = {};
            "Mod+C".center-column = {};

            "XF86AudioRaiseVolume".spawn = ["noctalia" "msg" "volume-up"];
            "XF86AudioLowerVolume".spawn = ["noctalia" "msg" "volume-down"];
            "XF86AudioMute".spawn = ["noctalia" "msg" "volume-mute"];
            "XF86AudioMicMute".spawn = ["noctalia" "msg" "mic-mute"];

            "XF86MonBrightnessUp".spawn = ["noctalia" "msg" "brightness-up"];
            "XF86MonBrightnessDown".spawn = ["noctalia" "msg" "brightness-down"];

            "Mod+Space".spawn = ["noctalia" "msg" "panel-toggle" "launcher"];
            "Mod+N".spawn = ["noctalia" "msg" "panel-toggle" "notifications"];
            "Mod+Comma".spawn = ["noctalia" "msg" "settings-toggle"];
            "Mod+Ctrl+L".spawn = ["noctalia" "msg" "panel-toggle" "session"];
          };
        };
      };
    };
  };
}
