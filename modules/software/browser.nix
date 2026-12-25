{...}: {
  flake.modules.nixos.software = {pkgs, ...}: {
    programs.firefox = {
      enable = true;
      preferences = {
        "browser.fullscreen.autohide" = false;
        "browser.download.start_downloads_in_tmp_dir" = true;
      };

      policies.Handlers = let
        openWithSystem = {
          action = "useSystemDefault";
          ask = false;
        };
      in {
        mimeTypes."application/x-ica" = openWithSystem;
        extensions.ica = openWithSystem;
      };
    };

    home-manager.users.daniel = {
      home.packages = with pkgs; [
        chromium
      ];
      xdg.mimeApps.defaultApplications = {
        "text/html" = ["firefox.desktop"];
        "x-scheme-handler/http" = ["firefox.desktop"];
        "x-scheme-handler/https" = ["firefox.desktop"];
        "x-scheme-handler/about" = ["firefox.desktop"];
        "x-scheme-handler/unknown" = ["firefox.desktop"];
      };

      xdg.desktopEntries.outlook = {
        name = "Outlook";
        genericName = "Email";
        comment = "Microsoft Outlook Web";
        exec = "chromium --app=https://outlook.office.com --class=Outlook";
        icon = "${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64/apps/ms-outlook.svg";
        terminal = false;
        categories = ["Network" "Email" "Office"];
        startupNotify = true;
        settings = {
          StartupWMClass = "Outlook";
        };
      };
    };
  };
}
