{...}: {
  flake.modules.nixos.docker = {
    virtualisation.docker = {
      enable = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
        flags = ["--all" "--filter" "until=336h"];
      };
    };
    users.users.daniel.extraGroups = ["docker"];
  };
}
