{...}: {
  flake.modules.nixos.base = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      vim
      wget
      neovim
      btop
      git
      tealdeer
      pciutils
      usbutils
      unzip
      zip
      p7zip
      unrar
    ];
  };
}
