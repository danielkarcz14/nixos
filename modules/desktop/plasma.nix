{inputs, ...}: {
  # KDE Plasma as a second session next to niri, mainly for work: KWin supports
  # _NET_WM_FULLSCREEN_MONITORS, so Citrix fullscreen spans all monitors.
  # Native KWin behaviour (no tiling scripts), GNOME Adwaita dark look with a
  # warm orange accent and a thin top bar.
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

    # Ready-made global themes to browse in System Settings → Colors & Themes →
    # Global Theme (the chosen one then gets pinned here).
    environment.systemPackages = with pkgs; [
      catppuccin-kde
      nordic
      qogir-kde
      whitesur-kde
      sweet-nova
      utterly-round-plasma-style
    ];

    home-manager.users.daniel = {lib, ...}: let
      # GNOME Adwaita dark palette, accent = GNOME orange.
      c = {
        window = "36,36,36"; # #242424
        view = "30,30,30"; # #1e1e1e
        header = "48,48,48"; # #303030
        button = "58,58,58"; # #3a3a3a
        alt = "42,42,42";
        text = "255,255,255";
        dim = "154,154,154";
        accent = "230,97,0"; # #e66100
        accentHover = "255,120,0"; # #ff7800
        link = "255,163,72";
        red = "237,51,59";
        yellow = "246,211,45";
        green = "87,227,137";
      };
      colorGroup = bg: altBg: ''
        BackgroundAlternate=${altBg}
        BackgroundNormal=${bg}
        DecorationFocus=${c.accent}
        DecorationHover=${c.accentHover}
        ForegroundActive=${c.accentHover}
        ForegroundInactive=${c.dim}
        ForegroundLink=${c.link}
        ForegroundNegative=${c.red}
        ForegroundNeutral=${c.yellow}
        ForegroundNormal=${c.text}
        ForegroundPositive=${c.green}
        ForegroundVisited=${c.link}
      '';
    in {
      imports = [inputs.plasma-manager.homeModules.plasma-manager];

      # Noctalia is the niri shell; Plasma brings its own panel.
      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";

      # Plasma rewrites these on login; let home-manager own them.
      gtk.gtk2.force = true;
      xdg.configFile."fontconfig/conf.d/10-hm-fonts.conf".force = true;

      xdg.dataFile."color-schemes/AdwaitaWarmDark.colors".text = ''
        [ColorEffects:Disabled]
        Color=56,56,56
        ColorAmount=0
        ColorEffect=0
        ContrastAmount=0.65
        ContrastEffect=1
        IntensityAmount=0.1
        IntensityEffect=2

        [ColorEffects:Inactive]
        ChangeSelectionColor=false
        Enable=false

        [Colors:Button]
        ${colorGroup c.button c.alt}
        [Colors:Complementary]
        ${colorGroup c.view c.window}
        [Colors:Header]
        ${colorGroup c.header c.window}
        [Colors:Header][Inactive]
        ${colorGroup c.window c.view}
        [Colors:Selection]
        BackgroundAlternate=${c.accent}
        BackgroundNormal=${c.accent}
        DecorationFocus=${c.accent}
        DecorationHover=${c.accentHover}
        ForegroundActive=${c.text}
        ForegroundInactive=${c.text}
        ForegroundLink=${c.text}
        ForegroundNegative=${c.text}
        ForegroundNeutral=${c.text}
        ForegroundNormal=${c.text}
        ForegroundPositive=${c.text}
        ForegroundVisited=${c.text}

        [Colors:Tooltip]
        ${colorGroup c.header c.window}
        [Colors:View]
        ${colorGroup c.view c.alt}
        [Colors:Window]
        ${colorGroup c.window c.alt}
        [General]
        ColorScheme=AdwaitaWarmDark
        Name=Adwaita Warm Dark
        shadeSortColumn=true

        [KDE]
        contrast=4

        [WM]
        activeBackground=${c.header}
        activeBlend=${c.header}
        activeForeground=${c.text}
        inactiveBackground=${c.window}
        inactiveBlend=${c.window}
        inactiveForeground=${c.dim}
      '';

      programs.plasma = {
        enable = true;

        workspace = {
          colorScheme = "AdwaitaWarmDark";
          theme = "breeze-dark";
          iconTheme = "Papirus-Dark";
          cursor = {
            theme = "catppuccin-mocha-dark-cursors";
            size = 24;
          };
          wallpaper = "${./theme/wallpaper.jpg}";
          splashScreen.theme = "None";
          windowDecorations = {
            library = "org.kde.breeze";
            theme = "Breeze";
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

        # Thin GNOME-style top bar: desktops left, clock centre, tray right.
        panels = [
          {
            location = "top";
            height = 28;
            floating = false;
            lengthMode = "fill";
            opacity = "opaque";
            hiding = "none";
            widgets = [
              {
                pager.general.showWindowOutlines = false;
              }
              {panelSpacer.expanding = true;}
              {
                digitalClock = {
                  time.format = "24h";
                  date = {
                    enable = true;
                    position = "adaptive";
                    format.custom = "ddd d. MMM";
                  };
                };
              }
              {panelSpacer.expanding = true;}
              {keyboardLayout.displayStyle = "label";}
              {
                systemTray.items = {
                  shown = [
                    "org.kde.plasma.networkmanagement"
                    "org.kde.plasma.volume"
                    "org.kde.plasma.battery"
                  ];
                  hidden = [
                    "org.kde.plasma.keyboardlayout"
                    "org.kde.plasma.clipboard"
                    "org.kde.plasma.devicenotifier"
                    "org.kde.plasma.cameraindicator"
                    "org.kde.plasma.manage-inputmethod"
                    "org.kde.kscreen"
                  ];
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
          titlebarButtons = {
            left = [];
            right = ["minimize" "maximize" "close"];
          };
        };

        configFile = {
          kdeglobals = {
            General.TerminalApplication = "ghostty";
            # Snappier animations (1.0 = default length).
            KDE.AnimationDurationFactor = 0.5;
          };
          baloofilerc."Basic Settings".Indexing-Enabled = false;
          kwinrc.Plugins.blurEnabled = false;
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
