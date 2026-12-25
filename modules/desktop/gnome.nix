{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.desktopManager.gnome.enable = true;

    environment.systemPackages = with pkgs.gnomeExtensions; [
      dash-to-dock
      blur-my-shell
      desktop-clock
    ];

    fonts.packages = [(pkgs.google-fonts.override {fonts = ["Jersey10"];})];

    home-manager.users.daniel = {lib, ...}: let
      wallpaper = "file://${./theme/gnome-wallpaper.jpg}";
    in {
      dconf.settings = {
        "org/gnome/desktop/interface" = lib.mkForce {
          color-scheme = "prefer-dark";
          accent-color = "purple";
          show-battery-percentage = true;
          monospace-font-name = "JetBrains Mono 11";
        };

        "org/gnome/desktop/wm/preferences".titlebar-font = "JetBrains Mono Bold 11";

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
          "blur-my-shell@aunetx"
          "azclock@azclock.gitlab.com"
          "niri-resize@daniel"
          "panel-font@daniel"
        ];

        "org/gnome/shell/extensions/blur-my-shell/applications" = {
          blur = true;
          enable-all = false;
          whitelist = ["com.mitchellh.ghostty"];
          opacity = 255;
          dynamic-opacity = false;
        };

        "org/gnome/shell/extensions/blur-my-shell/dash-to-dock".blur = false;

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
          hot-keys = false;
        };
      };

      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=GNOME";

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
