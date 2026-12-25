{...}: {
  # Stock GNOME as a second session next to niri, mainly for work: Mutter
  # supports _NET_WM_FULLSCREEN_MONITORS, so Citrix fullscreen spans all
  # monitors. Nothing about GNOME itself is configured; the only additions keep
  # niri's settings from leaking into it.
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.desktopManager.gnome.enable = true;

    environment.systemPackages = [
      pkgs.nordic
      pkgs.gnomeExtensions.user-themes
    ];

    home-manager.users.daniel = {
      # Noctalia is the niri shell; don't start it inside GNOME.
      systemd.user.services.noctalia.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=GNOME";

      # niri sets icons, font and cursor in the shared dconf when it starts;
      # put GNOME's defaults back when GNOME starts.
      systemd.user.services.gnome-stock-gtk-settings = {
        Unit = {
          Description = "Restore stock GTK settings for GNOME";
          ConditionEnvironment = "XDG_CURRENT_DESKTOP=GNOME";
          Before = ["gnome-session-initialized.target"];
        };
        Service = {
          Type = "oneshot";
          ExecStart = toString (pkgs.writeShellScript "gnome-stock-gtk-settings" ''
            gs="${pkgs.glib}/bin/gsettings reset org.gnome.desktop.interface"
            $gs icon-theme
            $gs font-name
            $gs cursor-theme
            $gs cursor-size
            ${pkgs.systemd}/bin/systemctl --user unset-environment XCURSOR_THEME XCURSOR_SIZE
          '');
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
