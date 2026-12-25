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

      home.packages = with pkgs; [
        adwaita-icon-theme
        catppuccin-cursors.mochaDark
      ];
    };
  };
}
