{...}: {
  flake.modules.nixos.plasma = {
    lib,
    pkgs,
    ...
  }: let
    qogir = pkgs.qogir-kde;

    variants = {
      light = {
        colorScheme = "QogirLight";
        icons = "Qogir-Light";
        plasmaTheme = "Qogir";
        decoration = "__aurorae__svg__Qogir-light-circle";
      };
      dark = {
        colorScheme = "QogirDark";
        icons = "Qogir-Dark";
        plasmaTheme = "Qogir-dark";
        decoration = "__aurorae__svg__Qogir-dark-circle";
      };
    };

    lookAndFeelId = name: "org.qogir.${name}.desktop";

    qogirAuto = pkgs.runCommand "qogir-auto" {} (''
        mkdir -p $out/share/plasma/plasmoids
        for p in ${./theme/plasmoids}/*; do
          cp -r $p $out/share/plasma/plasmoids/org.qogir.$(basename $p)
        done
        wp=$out/share/wallpapers/QogirAuto
        mkdir -p $wp/contents/images $wp/contents/images_dark
        cp ${qogir}/share/wallpapers/Qogir/contents/images/* $wp/contents/images/
        cp ${qogir}/share/wallpapers/Qogir-dark/contents/images/* $wp/contents/images_dark/
        echo '${builtins.toJSON {
          KPackageStructure = "Wallpaper/Images";
          KPlugin = {
            Id = "QogirAuto";
            Name = "Qogir";
            License = "GPL-3.0";
          };
        }}' > $wp/metadata.json
      ''
      + lib.concatStrings (lib.mapAttrsToList (name: v: let
          dir = "$out/share/plasma/look-and-feel/${lookAndFeelId name}";
        in ''
          mkdir -p ${dir}/contents
          echo '${builtins.toJSON {
            KPackageStructure = "Plasma/LookAndFeel";
            KPlugin = {
              Id = lookAndFeelId name;
              Name = "Qogir ${name}";
              License = "GPL-3.0";
            };
          }}' > ${dir}/metadata.json
          cat > ${dir}/contents/defaults <<'EOF'
          [kdeglobals][General]
          ColorScheme=${v.colorScheme}

          [kdeglobals][Icons]
          Theme=${v.icons}

          [kdeglobals][KDE]
          widgetStyle=Breeze

          [kcminputrc][Mouse]
          cursorTheme=Qogir

          [plasmarc][Theme]
          name=${v.plasmaTheme}

          [kwinrc][org.kde.kdecoration2]
          library=org.kde.kwin.aurorae
          theme=${v.decoration}
          BorderSize=None
          ButtonsOnLeft=
          ButtonsOnRight=IAX
          EOF
        '')
        variants));
  in {
    fonts.packages = [pkgs.inter];
    fonts.fontconfig.defaultFonts = {
      sansSerif = ["Inter"];
      monospace = ["JetBrains Mono"];
    };

    environment.systemPackages = [
      qogir
      pkgs.qogir-icon-theme
    ];

    home-manager.users.daniel = {
      home.packages = [qogirAuto];

      programs.starship = {
        enable = true;
        settings = {
          add_newline = false;
          format = "$directory$git_branch$character";
          directory = {
            style = "blue";
            truncation_length = 3;
            truncate_to_repo = false;
          };
          git_branch = {
            format = "[$branch]($style) ";
            style = "bright-black";
          };
          character = {
            success_symbol = "[❯](bright-black)";
            error_symbol = "[❯](red)";
          };
        };
      };

      gtk.font = {
        name = "Inter";
        size = 10;
      };

      programs.plasma = {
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

        workspace = {
          wallpaper = "${qogirAuto}/share/wallpapers/QogirAuto";
          cursor.theme = "Qogir";
        };

        configFile.kdeglobals = {
          General.TerminalApplication = "ghostty";
          KDE = {
            AutomaticLookAndFeel = true;
            DefaultLightLookAndFeel = lookAndFeelId "light";
            DefaultDarkLookAndFeel = lookAndFeelId "dark";
          };
        };

        desktop.mouseActions = {
          middleClick = "paste";
          rightClick = "contextMenu";
        };

        panels = [
          {
            location = "bottom";
            height = 46;
            floating = false;
            lengthMode = "fill";
            opacity = "opaque";
            hiding = "none";
            widgets = [
              {
                panelSpacer.expanding = true;
              }
              {
                kickoff = {
                  icon = "view-app-grid";
                  sidebarPosition = "left";
                  favoritesDisplayMode = "grid";
                  applicationsDisplayMode = "list";
                  showActionButtonCaptions = true;
                  showButtonsFor.custom = ["suspend" "reboot" "shutdown"];
                };
              }
              "org.qogir.search"
              {
                iconTasks = {
                  iconsOnly = true;
                  launchers = [
                    "applications:org.kde.dolphin.desktop"
                    "applications:com.mitchellh.ghostty.desktop"
                    "applications:firefox.desktop"
                    "applications:clion.desktop"
                    "applications:slack.desktop"
                    "applications:teams-for-linux.desktop"
                    "applications:outlook.desktop"
                    "applications:discord.desktop"
                    "applications:spotify.desktop"
                    "applications:selfservice.desktop"
                  ];
                  appearance.iconSpacing = "small";
                };
              }
              {
                panelSpacer.expanding = true;
              }
              "org.qogir.sysinfo"
              {
                keyboardLayout.displayStyle = "label";
              }
              {
                systemTray.items = {
                  shown = [
                    "org.kde.plasma.networkmanagement"
                    "org.kde.plasma.volume"
                  ];
                  hidden = [
                    "org.kde.plasma.battery"
                    "org.kde.plasma.keyboardlayout"
                    "org.kde.plasma.notifications"
                    "org.kde.plasma.clipboard"
                    "org.kde.plasma.devicenotifier"
                    "org.kde.plasma.cameraindicator"
                    "org.kde.plasma.manage-inputmethod"
                    "org.kde.kscreen"
                  ];
                };
              }
              "org.qogir.battery"
              {
                digitalClock = {
                  time.format = "24h";
                  date = {
                    enable = true;
                    position = "belowTime";
                    format.custom = "dd.MM.yyyy";
                  };
                  font = {
                    family = "Inter";
                    size = 8;
                  };
                };
              }
              "org.kde.plasma.notifications"
            ];
          }
        ];

        desktop.widgets = [
          {
            name = "org.kde.plasma.trash";
            position = {
              horizontal = 1350;
              vertical = 760;
            };
            size = {
              width = 72;
              height = 80;
            };
          }
        ];

        input.touchpads = [
          {
            name = "ASUE140D:00 04F3:31B9 Touchpad";
            vendorId = "04f3";
            productId = "31b9";
            naturalScroll = true;
            tapToClick = true;
          }
        ];
      };
    };
  };
}
