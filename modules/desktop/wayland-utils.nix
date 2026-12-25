{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    home-manager.users.daniel = {
      home.packages = with pkgs; [
        wl-clipboard
        xwayland-satellite

        nerd-fonts.jetbrains-mono
        nerd-fonts.lilex
        nerd-fonts.symbols-only
      ];
    };
  };
}
