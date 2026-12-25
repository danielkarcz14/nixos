{...}: {
  flake.modules.nixos.desktop = {
    home-manager.users.daniel = {config, ...}: {
      # Start the single Ghostty instance with niri (home-manager only links the
      # unit for D-Bus activation, so the first window was a cold start). Tied
      # to niri.service so it doesn't also start inside GNOME.
      xdg.configFile."systemd/user/niri.service.wants/app-com.mitchellh.ghostty.service".source = "${config.programs.ghostty.package}/share/systemd/user/app-com.mitchellh.ghostty.service";

      programs.ghostty = {
        enable = true;
        settings = {
          theme = "light:minimal-light,dark:minimal-dark";
          # Translucent, blurred background; text itself stays fully opaque.
          # niri blurs it natively, GNOME via Blur my Shell (see gnome.nix).
          background-opacity = 0.85;
          background-blur = true;
          window-padding-color = "extend";

          font-family = "JetBrains Mono";
          # Title bar in GNOME (niri has none), matching the top bar.
          window-title-font-family = "JetBrains Mono";
          font-size = 13;

          window-padding-x = 14;
          window-padding-y = 14;
          cursor-style = "block";

          window-decoration = "server";

          # Reuse the instance started below, so new windows open instantly
          # instead of cold-starting GTK every time.
          gtk-single-instance = true;
        };

        themes = {
          minimal-dark = {
            background = "131519";
            foreground = "c9ced6";
            cursor-color = "e4e7ec";
            selection-background = "283140";
            selection-foreground = "e4e7ec";
            palette = [
              "0=#262a33"
              "1=#f28b82"
              "2=#7fc8a9"
              "3=#e0c27f"
              "4=#8ab4f8"
              "5=#c3a6f5"
              "6=#7dcfd6"
              "7=#c9ced6"
              "8=#959ca8"
              "9=#f6a9a2"
              "10=#9dd7be"
              "11=#ebd39e"
              "12=#aecbfa"
              "13=#d5bff8"
              "14=#9edde2"
              "15=#e4e7ec"
            ];
          };
          minimal-light = {
            background = "fbfbfc";
            foreground = "2a2e36";
            cursor-color = "1c1f25";
            selection-background = "dee5f4";
            selection-foreground = "1c1f25";
            palette = [
              "0=#2a2e36"
              "1=#c5221f"
              "2=#1f7a4d"
              "3=#8a6100"
              "4=#2f66d0"
              "5=#7a4fc4"
              "6=#0e7c86"
              "7=#d4d9e1"
              "8=#5a616d"
              "9=#d93c38"
              "10=#279660"
              "11=#a87700"
              "12=#4a7fe0"
              "13=#9168d6"
              "14=#12949f"
              "15=#eceef2"
            ];
          };
        };
      };
    };
  };
}
