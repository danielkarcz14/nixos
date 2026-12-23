{ ... }:
{
  flake.modules.nixos.software =
    { pkgs, ... }:
    {
      home-manager.users.daniel = {
        home.packages = with pkgs; [
          slack
          discord
          teams-for-linux
        ];

        xdg.mimeApps.defaultApplications."x-scheme-handler/slack" = [ "slack.desktop" ];
      };
    };
}
