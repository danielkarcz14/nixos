{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.gvfs.enable = true;

    home-manager.users.daniel = {
      home.packages = with pkgs; [
        nautilus
        loupe
      ];

      xdg.mimeApps.defaultApplications = {
        "inode/directory" = ["org.gnome.Nautilus.desktop"];
        "image/png" = ["org.gnome.Loupe.desktop"];
        "image/jpeg" = ["org.gnome.Loupe.desktop"];
        "image/webp" = ["org.gnome.Loupe.desktop"];
        "image/gif" = ["org.gnome.Loupe.desktop"];
        "image/heic" = ["org.gnome.Loupe.desktop"];
      };

      wayland.windowManager.niri.settings.binds = {
        "Mod+E".spawn = ["nautilus"];
      };
    };
  };
}
