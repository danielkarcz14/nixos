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

      # The gtk module would also write font/icons to dconf, which is shared
      # with GNOME; gnome.nix owns org/gnome/desktop/interface instead and niri
      # applies these at startup (niri-gtk-settings in compositor.nix).

      home.packages = with pkgs; [
        adwaita-icon-theme
        catppuccin-cursors.mochaDark
      ];
    };
  };
}
