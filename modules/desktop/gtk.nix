{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    home-manager.users.daniel = {lib, ...}: {
      gtk = {
        enable = true;
        font = {
          name = "Inter";
          size = 10;
        };
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
      };

      # Don't write these to dconf: it's shared with the stock GNOME session.
      # niri applies them at startup instead (niri-gtk-settings in compositor.nix).
      dconf.settings."org/gnome/desktop/interface" = lib.mkForce {};

      home.packages = with pkgs; [
        adwaita-icon-theme
        catppuccin-cursors.mochaDark
      ];
    };
  };
}
