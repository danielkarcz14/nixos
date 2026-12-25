{...}: {
  # GNOME keyboard shortcuts close to the niri ones.
  flake.modules.nixos.desktop = {
    home-manager.users.daniel = {lib, ...}: let
      workspaces = lib.range 1 9;
      perWorkspace = f: lib.listToAttrs (map f workspaces);
      terminal = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/";
      files = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/files/";
    in {
      dconf.settings = {
        "org/gnome/desktop/wm/keybindings" =
          {
            close = ["<Super>q"];
            toggle-maximized = ["<Super>f"];
            toggle-fullscreen = ["<Super><Shift>f"];
            begin-resize = ["<Super>r"];
            switch-to-workspace-right = ["<Super>u"];
            switch-to-workspace-left = ["<Super>i"];
            move-to-workspace-right = ["<Super><Control>u"];
            move-to-workspace-left = ["<Super><Control>i"];
          }
          // perWorkspace (n: lib.nameValuePair "switch-to-workspace-${toString n}" ["<Super>${toString n}"])
          // perWorkspace (n: lib.nameValuePair "move-to-workspace-${toString n}" ["<Super><Shift>${toString n}"]);

        # Super+1..9 launch dock apps by default; free them for workspaces.
        "org/gnome/shell/keybindings" =
          {
            toggle-application-view = ["<Super>d"];
          }
          // perWorkspace (n: lib.nameValuePair "switch-to-application-${toString n}" []);

        # Super+Escape restores shortcuts inhibited by apps by default.
        "org/gnome/mutter/wayland/keybindings".restore-shortcuts = [];

        "org/gnome/settings-daemon/plugins/media-keys" = {
          screensaver = ["<Super>Escape"];
          custom-keybindings = [terminal files];
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
          name = "Terminal";
          command = "ghostty";
          binding = "<Super>t";
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/files" = {
          name = "Files";
          command = "nautilus";
          binding = "<Super>e";
        };
      };
    };
  };
}
