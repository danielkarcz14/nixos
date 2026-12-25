{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    home-manager.users.daniel = {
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

      home.pointerCursor = {
        enable = true;
        package = pkgs.catppuccin-cursors.mochaDark;
        name = "catppuccin-mocha-dark-cursors";
        size = 24;
        gtk.enable = true;
      };

      home.packages = with pkgs; [
        adwaita-icon-theme
      ];
    };
  };
}
