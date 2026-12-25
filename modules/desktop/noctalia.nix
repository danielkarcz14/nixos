{inputs, ...}: {
  flake.modules.nixos.desktop = {
    imports = [inputs.noctalia.nixosModules.default];

    programs.noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };

    home-manager.users.daniel = {
      lib,
      pkgs,
      ...
    }: let
      wallpaper = "${./theme/wallpaper.jpg}";
    in {
      imports = [inputs.noctalia.homeModules.default];

      home.activation.noctaliaSettings = lib.hm.dag.entryAfter ["writeBoundary"] ''
        f="$HOME/.local/state/noctalia/settings.toml"
        if [ -L "$f" ]; then rm "$f"; fi
        if [ -f "$f" ] && ${pkgs.gnugrep}/bin/grep -qE '^\[wallpaper\]$' "$f"; then
          tmp=$(${pkgs.coreutils}/bin/mktemp "$f.XXXXXX")
          ${pkgs.gawk}/bin/awk '
            /^\[wallpaper\]$/ { skip = 1; next }
            skip && /^[[:space:]]*\[/ && !/^[[:space:]]*\[wallpaper\./ { skip = 0 }
            !skip { print }
          ' "$f" > "$tmp"
          ${pkgs.coreutils}/bin/mv "$tmp" "$f"
        fi
      '';

      systemd.user.services.noctalia.Service.Environment = ["NIXOS_OZONE_WL=1"];

      programs.noctalia = {
        enable = true;
        systemd.enable = true;
        settings = {
          shell = {
            font_family = "JetBrains Mono";
            screenshot.directory = "~/Screenshots";
          };

          theme = {
            mode = "dark";
            source = "wallpaper";
            wallpaper_scheme = "m3-content";
          };

          wallpaper = {
            enabled = true;
            fill_mode = "fit";
            default.path = wallpaper;
          };

          location.auto_locate = true;

          bar.default = {
            thickness = 30;
            background_opacity = 0.9;
            font_family = "JetBrains Mono";
            margin_edge = 0;
            margin_ends = 0;
            radius = 0;
            widget_spacing = 10;
            start = [
              "workspaces"
              "ram"
              "cpu"
              "temp"
            ];
            center = [
              "media"
              "clock"
            ];
            end = [
              "keyboard_layout"
              "weather"
              "volume"
              "battery"
              "tray"
              "session"
            ];
          };

          widget.battery.enabled = lib.mkDefault false;

          dock = {
            enabled = true;
            auto_hide = true;
            reserve_space = false;
            shadow = false;
            show_running = false;
            background_opacity = 0.8;
            icon_size = 30;
            magnification_scale = 1.3;
            main_axis_padding = 15;
            launcher_position = "start";
            pinned = [
              "spotify"
              "firefox"
              "org.gnome.Nautilus"
              "slack"
              "teams-for-linux"
              "chrome-faolnafnngnfdaknnbpnkhgohbobgegn-Default"
            ];
          };

          desktop_widgets = {
            schema_version = 2;
            widget_order = [
              "desktop-widget-0000000000000001"
              "desktop-widget-0000000000000002"
            ];
            grid = {
              cell_size = 64;
              major_interval = 4;
              visible = true;
            };
            widget = {
              desktop-widget-0000000000000001 = {
                type = "clock";
                output = "DP-2";
                cx = 1720.0;
                cy = 1296.0;
                box_width = 448.0;
                box_height = 128.0;
                placement_width = 3440.0;
                placement_height = 1440.0;
                rotation = 0.0;
                settings = {
                  clock_style = "digital";
                  format = "{:%H:%M:%S}";
                  font_family = "JetBrains Mono";
                  background = false;
                  background_opacity = 0.0;
                  shadow = false;
                };
              };
              desktop-widget-0000000000000002 = {
                type = "clock";
                output = "DP-2";
                cx = 1720.0;
                cy = 1200.0;
                box_width = 704.0;
                box_height = 64.0;
                placement_width = 3440.0;
                placement_height = 1440.0;
                rotation = 0.0;
                settings = {
                  format = "%A, %d %B %Y";
                  font_family = "JetBrains Mono";
                  background = false;
                  background_opacity = 0.0;
                  shadow = false;
                };
              };
            };
          };
        };
      };
    };
  };
}
