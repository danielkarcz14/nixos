{...}: {
  # Stock GNOME as a second session next to niri, mainly for work: Mutter
  # supports _NET_WM_FULLSCREEN_MONITORS, so Citrix fullscreen spans all
  # monitors. Look: dark style, purple accent, own wallpaper, Dash to Dock at
  # the bottom, blurred top bar, desktop widgets; niri's GTK settings are kept
  # out of it.
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.desktopManager.gnome.enable = true;

    environment.systemPackages = with pkgs.gnomeExtensions; [
      dash-to-dock
      blur-my-shell
      desktop-clock # "Desktop Widgets": pixel clock/date widgets on the desktop
    ];

    # Pixel font for the desktop widgets.
    fonts.packages = [(pkgs.google-fonts.override {fonts = ["Jersey10"];})];

    home-manager.users.daniel = {lib, ...}: let
      wallpaper = "file://${./theme/gnome-wallpaper.jpg}";
    in {
      dconf.settings = {
        # Only these keys; overrides what home-manager's gtk module would write
        # here (font, icons), which belongs to niri.
        "org/gnome/desktop/interface" = lib.mkForce {
          color-scheme = "prefer-dark";
          accent-color = "purple";
          show-battery-percentage = true;
          monospace-font-name = "JetBrains Mono 11";
        };

        # Title bars GNOME draws itself (X11 apps).
        "org/gnome/desktop/wm/preferences".titlebar-font = "JetBrains Mono Bold 11";

        # US + Czech (QWERTY) like niri; the layout indicator shows up in the
        # top bar. Switch with Alt+Shift (as in niri) or Super+Space.
        "org/gnome/desktop/input-sources" = {
          sources = [
            (lib.hm.gvariant.mkTuple ["xkb" "us"])
            (lib.hm.gvariant.mkTuple ["xkb" "cz+qwerty"])
          ];
          xkb-options = ["grp:alt_shift_toggle"];
        };

        "org/gnome/desktop/background" = {
          picture-uri = wallpaper;
          picture-uri-dark = wallpaper;
          picture-options = "zoom";
        };
        "org/gnome/desktop/screensaver".picture-uri = wallpaper;

        "org/gnome/shell".enabled-extensions = [
          "dash-to-dock@micxgx.gmail.com"
          "blur-my-shell@aunetx" # translucent blurred top bar (its default)
          "azclock@azclock.gitlab.com"
          "niri-resize@daniel" # Super+R width presets, see gnome-keybindings.nix
          "panel-font@daniel" # JetBrains Mono in the top bar
        ];

        # Blur behind Ghostty's translucent background (GNOME lacks the blur
        # protocol niri supports).
        "org/gnome/shell/extensions/blur-my-shell/applications" = {
          blur = true;
          enable-all = false;
          whitelist = ["com.mitchellh.ghostty"];
          opacity = 255;
          # Keep the blur on the focused window too (default makes it opaque).
          dynamic-opacity = false;
        };

        # No blur under the dock: the static blur goes black after shell style
        # reloads and the live one can't do rounded corners. The dock draws its
        # own translucent rounded background instead.
        "org/gnome/shell/extensions/blur-my-shell/dash-to-dock".blur = false;

        # Floating dock at the bottom, app grid button at the end.
        "org/gnome/shell/extensions/dash-to-dock" = {
          dock-position = "BOTTOM";
          extend-height = false;
          dock-fixed = false;
          intellihide = true;
          show-apps-at-top = false;
          dash-max-icon-size = 40;
          custom-theme-shrink = true;
          running-indicator-style = "DOTS";
          transparency-mode = "FIXED";
          background-opacity = 0.55;
          # Its Super+1..9 app hotkeys would shadow the workspace shortcuts.
          hot-keys = false;
        };
      };

      # Noctalia is the niri shell; don't start it inside GNOME.
      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=GNOME";

      # niri sets icons, font and cursor in the shared dconf when it starts;
      # put GNOME's defaults back when GNOME starts.
      systemd.user.services.gnome-stock-gtk-settings = {
        Unit = {
          Description = "GTK settings for GNOME (icons, cursor stock; JetBrains Mono UI font)";
          ConditionEnvironment = "XDG_CURRENT_DESKTOP=GNOME";
          Before = ["gnome-session-initialized.target"];
        };
        Service = {
          Type = "oneshot";
          ExecStart = toString (pkgs.writeShellScript "gnome-stock-gtk-settings" ''
            gs="${pkgs.glib}/bin/gsettings reset org.gnome.desktop.interface"
            $gs icon-theme
            # JetBrains Mono for GNOME's UI (niri sets Inter when it starts).
            ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface font-name 'JetBrains Mono 11'
            $gs cursor-theme
            $gs cursor-size
            ${pkgs.systemd}/bin/systemctl --user unset-environment XCURSOR_THEME XCURSOR_SIZE
          '');
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
