{...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    environment.systemPackages = [
      (pkgs.runCommand "gnome-shell-extension-panel-font" {} ''
        mkdir -p $out/share/gnome-shell/extensions
        cp -r ${./gnome-panel-font} $out/share/gnome-shell/extensions/panel-font@daniel
      '')
      (pkgs.runCommand "gnome-shell-extension-niri-resize" {nativeBuildInputs = [pkgs.glib];} ''
        d=$out/share/gnome-shell/extensions/niri-resize@daniel
        mkdir -p $d
        cp -r ${./gnome-niri-resize}/. $d/
        chmod -R u+w $d
        glib-compile-schemas $d/schemas
      '')
    ];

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
            begin-resize = [];
            switch-to-workspace-right = ["<Super>u"];
            switch-to-workspace-left = ["<Super>i"];
            move-to-workspace-right = ["<Super><Control>u"];
            move-to-workspace-left = ["<Super><Control>i"];
          }
          // perWorkspace (n: lib.nameValuePair "switch-to-workspace-${toString n}" ["<Super>${toString n}"])
          // perWorkspace (n: lib.nameValuePair "move-to-workspace-${toString n}" ["<Super><Shift>${toString n}"]);

        "org/gnome/shell/keybindings" =
          {
            toggle-application-view = ["<Super>d"];
          }
          // perWorkspace (n: lib.nameValuePair "switch-to-application-${toString n}" []);

        "org/gnome/mutter/wayland/keybindings".restore-shortcuts = [];

        "org/gnome/settings-daemon/plugins/media-keys" = {
          screensaver = ["<Super>Escape"];
          logout = ["<Super><Shift>e"];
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
