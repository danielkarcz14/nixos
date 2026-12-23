{...}: {
  flake.modules.nixos.base = {
    nix.settings = {
      experimental-features = ["nix-command" "flakes"];

      extra-substituters = [
        "https://noctalia.cachix.org"
      ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };

    nix.settings.auto-optimise-store = true;

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    nix.channel.enable = false;

    boot.loader.grub.configurationLimit = 10;

    services.journald.settings.Journal.SystemMaxUse = "200M";

    nixpkgs.config.allowUnfree = true;
  };
}
