{inputs, ...}: {
  # KDE Plasma as a second session next to niri, mainly for work: KWin supports
  # _NET_WM_FULLSCREEN_MONITORS, so Citrix fullscreen spans all monitors.
  # Native KWin behaviour (no tiling scripts) and the WhiteSur dark global theme
  # as shipped, including its macOS-style top bar.
  flake.modules.nixos.desktop = {pkgs, ...}: let
    whitesur = pkgs.whitesur-kde;
  in {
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
      whitesur-kde
      whitesur-icon-theme
      whitesur-cursors
      kdePackages.qtstyleplugin-kvantum
    ];

    home-manager.users.daniel = {
      imports = [inputs.plasma-manager.homeModules.plasma-manager];

      # Noctalia is the niri shell; Plasma brings its own panel.
      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";

      # Plasma rewrites these on login; let home-manager own them.
      gtk.gtk2.force = true;
      xdg.configFile."fontconfig/conf.d/10-hm-fonts.conf".force = true;

      # WhiteSur's widget style is a Kvantum theme.
      xdg.configFile."Kvantum/kvantum.kvconfig".text = ''
        [General]
        theme=WhiteSurDark
      '';

      programs.plasma = {
        enable = true;

        workspace = {
          lookAndFeel = "com.github.vinceliuice.WhiteSur-dark";
          colorScheme = "WhiteSurDark";
          theme = "WhiteSur-dark";
          iconTheme = "WhiteSur-dark";
          widgetStyle = "kvantum-dark";
          cursor = {
            theme = "WhiteSur-cursors";
            size = 24;
          };
          wallpaper = "${whitesur}/share/wallpapers/WhiteSur-dark/contents/images/3840x2160.jpg";
          splashScreen.theme = "None";
          windowDecorations = {
            library = "org.kde.kwin.aurorae";
            theme = "__aurorae__svg__WhiteSur-dark";
          };
        };

        fonts = let
          inter = size: {
            family = "Inter";
            pointSize = size;
          };
        in {
          general = inter 10;
          menu = inter 10;
          toolbar = inter 10;
          windowTitle = inter 10;
          small = inter 8;
          fixedWidth = {
            family = "JetBrains Mono";
            pointSize = 10;
          };
        };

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

        # WhiteSur's Plasma 6 panel template (plasma/layout-templates/WhiteSurPanel):
        # macOS-style top bar. Its split clock plasmoid is Plasma 5 only, so the
        # standard clock shows the date beside the time instead.
        panels = [
          {
            location = "top";
            height = 27;
            floating = false;
            lengthMode = "fill";
            hiding = "none";
            widgets = [
              {kickoff.icon = "start-here-kde-symbolic";}
              "org.kde.plasma.appmenu"
              {panelSpacer.expanding = true;}
              {
                systemTray.items = {
                  shown = [
                    "org.kde.plasma.networkmanagement"
                    "org.kde.plasma.volume"
                    "org.kde.plasma.battery"
                  ];
                  hidden = [
                    "org.kde.plasma.clipboard"
                    "org.kde.plasma.devicenotifier"
                    "org.kde.plasma.cameraindicator"
                    "org.kde.plasma.manage-inputmethod"
                    "org.kde.kscreen"
                  ];
                };
              }
              {
                digitalClock = {
                  time.format = "24h";
                  date = {
                    enable = true;
                    position = "besideTime";
                    format.custom = "ddd d. MMM";
                  };
                };
              }
              "org.kde.milou"
            ];
          }
          # The dock from WhiteSur's screenshots is Latte (latte-dock/WhiteSur.layout.latte,
          # Plasma 5 only). Same settings as a native panel: bottom centre, 48 px
          # icons, dodges windows, slightly translucent.
          {
            location = "bottom";
            alignment = "center";
            lengthMode = "fit";
            floating = true;
            height = 60;
            hiding = "dodgewindows";
            opacity = "translucent";
            widgets = [
              {
                iconTasks = {
                  iconsOnly = true;
                  launchers = [
                    "applications:org.gnome.Nautilus.desktop"
                    "applications:firefox.desktop"
                    "applications:com.mitchellh.ghostty.desktop"
                    "applications:slack.desktop"
                    "applications:teams-for-linux.desktop"
                    "applications:outlook.desktop"
                    "applications:selfservice.desktop"
                    "applications:obsidian.desktop"
                    "applications:clion.desktop"
                    "applications:spotify.desktop"
                    "applications:systemsettings.desktop"
                  ];
                  appearance = {
                    showTooltips = true;
                    highlightWindows = false;
                    indicateAudioStreams = true;
                    iconSpacing = "medium";
                  };
                };
              }
            ];
          }
        ];

        kwin = {
          virtualDesktops = {
            number = 4;
            rows = 1;
          };
          # macOS-style traffic lights on the left, as WhiteSur intends.
          titlebarButtons = {
            left = ["close" "minimize" "maximize"];
            right = [];
          };
        };

        configFile = {
          kdeglobals = {
            General.TerminalApplication = "ghostty";
            # Snappier animations (1.0 = default length).
            KDE.AnimationDurationFactor = 0.5;
          };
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
