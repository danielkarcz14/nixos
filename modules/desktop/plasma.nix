{inputs, ...}: {
  # KDE Plasma as a second session next to niri, mainly for work: KWin supports
  # _NET_WM_FULLSCREEN_MONITORS, so Citrix fullscreen spans all monitors.
  # Stock Plasma with the Nordic global theme applied as shipped; only input
  # settings and keyboard shortcuts are configured on top.
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.defaultSession = "niri";

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa
      khelpcenter
      kate
      konsole
      okular
      krdp
      discover
      dolphin
      plasma-browser-integration
    ];

    environment.systemPackages = with pkgs; [
      nordic
      candy-icons
      kdePackages.qtstyleplugin-kvantum
    ];

    home-manager.users.daniel = {
      imports = [inputs.plasma-manager.homeModules.plasma-manager];

      # Noctalia is the niri shell; Plasma brings its own panel.
      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";

      # Plasma rewrites these on login; let home-manager own them.
      gtk.gtk2.force = true;
      xdg.configFile."fontconfig/conf.d/10-hm-fonts.conf".force = true;

      # Nordic's widget style is the Nordic Kvantum theme.
      xdg.configFile."Kvantum/kvantum.kvconfig".text = ''
        [General]
        theme=Nordic
      '';

      # The Nordic global theme asks for the icon theme "candy-Nordic-green":
      # candy app icons with Nordic's green folders. Nothing ships it, so
      # combine the two here.
      xdg.dataFile."icons/candy-Nordic-green/index.theme".text = ''
        [Icon Theme]
        Name=candy-Nordic-green
        Comment=Candy icons with Nordic folders
        Inherits=candy-icons,Nordic-green
        Directories=
      '';

      programs.plasma = {
        enable = true;

        # Wipe the Plasma config files plasma-manager knows about on every
        # rebuild, so everything not set here stays stock.
        overrideConfig = true;

        workspace.lookAndFeel = "Nordic";

        # Same as ticking "Use desktop layout from theme" in System Settings:
        # Nordic has no layout of its own, so this restores the stock panel
        # (and drops the old custom panels). Runs once per change of this text.
        startup.startupScript.nordicLayout.text = "plasma-apply-lookandfeel --apply Nordic --resetLayout";

        input = {
          keyboard = {
            layouts = [
              {layout = "us";}
              {
                layout = "cz";
                variant = "qwerty";
              }
            ];
            options = ["grp:alt_shift_toggle"];
          };
          touchpads = [
            {
              name = "ASUE140D:00 04F3:31B9 Touchpad";
              vendorId = "04f3";
              productId = "31b9";
              naturalScroll = true;
              tapToClick = true;
            }
          ];
        };

        kwin.virtualDesktops = {
          number = 4;
          rows = 1;
        };

        configFile = {
          kdeglobals.General.TerminalApplication = "ghostty";
          baloofilerc."Basic Settings".Indexing-Enabled = false;
        };

        hotkeys.commands = {
          terminal = {
            name = "Terminal";
            key = "Meta+T";
            command = "ghostty";
          };
          files = {
            name = "Files";
            key = "Meta+E";
            command = "nautilus";
          };
        };

        # Close to the niri keys where KDE has an equivalent.
        shortcuts = {
          "services/org.kde.krunner.desktop"._launch = ["Meta+Space" "Meta+D"];

          ksmserver = {
            "Lock Session" = ["Meta+Escape" "Screensaver"];
            "Log Out" = "Meta+Shift+E";
          };

          kwin = {
            "Window Close" = "Meta+Q";
            "Window Maximize" = "Meta+F";
            "Window Fullscreen" = "Meta+Shift+F";
            "Overview" = "Meta+Tab";
            "Show Desktop" = "none";
            "Edit Tiles" = "none";

            "Switch Window Left" = "Meta+H";
            "Switch Window Right" = "Meta+L";
            "Switch Window Up" = "Meta+K";
            "Switch Window Down" = "Meta+J";

            "Window Quick Tile Left" = ["Meta+Left" "Meta+Shift+H"];
            "Window Quick Tile Right" = ["Meta+Right" "Meta+Shift+L"];
            "Window Quick Tile Top" = ["Meta+Up" "Meta+Shift+K"];
            "Window Quick Tile Bottom" = ["Meta+Down" "Meta+Shift+J"];

            "Window to Next Screen" = "Meta+Ctrl+Shift+Right";
            "Window to Previous Screen" = "Meta+Ctrl+Shift+Left";
            "Switch to Next Screen" = "Meta+Ctrl+Right";
            "Switch to Previous Screen" = "Meta+Ctrl+Left";

            "Switch to Next Desktop" = "Meta+U";
            "Switch to Previous Desktop" = "Meta+I";
            "Window to Next Desktop" = "Meta+Ctrl+U";
            "Window to Previous Desktop" = "Meta+Ctrl+I";
            "Switch to Desktop 1" = "Meta+1";
            "Switch to Desktop 2" = "Meta+2";
            "Switch to Desktop 3" = "Meta+3";
            "Switch to Desktop 4" = "Meta+4";
            "Window to Desktop 1" = "Meta+Shift+1";
            "Window to Desktop 2" = "Meta+Shift+2";
            "Window to Desktop 3" = "Meta+Shift+3";
            "Window to Desktop 4" = "Meta+Shift+4";
          };
        };
      };
    };
  };
}
