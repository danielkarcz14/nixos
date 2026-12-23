{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.gvfs.enable = true;

    environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    home-manager.users.daniel = {
      home.packages = with pkgs; [
        kdePackages.dolphin
        kdePackages.kio-extras
        kdePackages.ffmpegthumbs
        kdePackages.kdegraphics-thumbnailers
        loupe
      ];

      xdg.mimeApps.defaultApplications = {
        "inode/directory" = ["org.kde.dolphin.desktop"];
        "image/png" = ["org.gnome.Loupe.desktop"];
        "image/jpeg" = ["org.gnome.Loupe.desktop"];
        "image/webp" = ["org.gnome.Loupe.desktop"];
        "image/gif" = ["org.gnome.Loupe.desktop"];
        "image/heic" = ["org.gnome.Loupe.desktop"];
      };

      wayland.windowManager.niri.settings.binds = {
        "Mod+E".spawn = ["dolphin"];
      };
    };
  };
}
