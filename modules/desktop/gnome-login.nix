{...}: {
  # GDM login screen styled like the lock screen: softly blurred wallpaper,
  # the lock screen's translucent entry/user list, dark style, JetBrains Mono,
  # no logo. GDM ignores user
  # settings and its background is hard-coded in GNOME Shell's theme, so the
  # theme is patched to load /etc/gdm/background.jpg (gnome-shell gets built
  # locally when it updates; changing the image itself needs no rebuild).
  flake.modules.nixos.desktop = {pkgs, ...}: let
    # Softly blurred wallpaper, barely darkened.
    loginBackground = pkgs.runCommand "gdm-background.jpg" {nativeBuildInputs = [pkgs.imagemagick];} ''
      magick ${./theme/gnome-wallpaper.jpg} -resize 1920x -blur 0x12 -modulate 95 -quality 92 $out
    '';
  in {
    nixpkgs.overlays = [
      (final: prev: {
        gnome-shell = prev.gnome-shell.overrideAttrs (old: {
          nativeBuildInputs = old.nativeBuildInputs ++ [prev.glib.dev];
          postFixup =
            (old.postFixup or "")
            + ''
              res=$out/share/gnome-shell/gnome-shell-theme.gresource
              work=$(mktemp -d)
              prefix=/org/gnome/shell/theme
              files=$(gresource list $res)
              for f in $files; do
                mkdir -p $work/$(dirname ''${f#$prefix/})
                gresource extract $res $f > $work/''${f#$prefix/}
              done
              for css in gnome-shell-dark.css gnome-shell-light.css; do
                cat >> $work/$css <<'EOF'

              #lockDialogGroup {
                background: #222226 url("file:///etc/gdm/background.jpg");
                background-size: cover;
                background-position: center;
              }

              /* User list and password entry: the lock screen's translucent
                 white style for every state (GNOME's combined states like
                 :focus:hover would otherwise fall back to solid grey). */
              .login-dialog .login-dialog-prompt-entry {
                background-color: rgba(250, 250, 251, 0.1) !important;
                color: rgba(250, 250, 251, 0.7);
              }
              .login-dialog .login-dialog-prompt-entry:hover {
                background-color: rgba(255, 255, 255, 0.14) !important;
                color: #fafafb;
              }
              .login-dialog .login-dialog-prompt-entry:focus,
              .login-dialog .login-dialog-prompt-entry:focus:hover {
                box-shadow: inset 0 0 0 2px rgba(250, 250, 251, 0.32) !important;
                background-color: rgba(250, 250, 251, 0.12) !important;
                color: #fafafb;
              }
              .login-dialog .login-dialog-prompt-entry:insensitive {
                background-color: rgba(250, 250, 251, 0.08) !important;
                color: rgba(250, 250, 251, 0.5);
              }
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item {
                background-color: rgba(250, 250, 251, 0.1) !important;
              }
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:hover {
                background-color: rgba(255, 255, 255, 0.14) !important;
              }
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:focus,
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:selected,
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:focus:hover,
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:selected:hover,
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:active:focus {
                box-shadow: inset 0 0 0 2px rgba(250, 250, 251, 0.32) !important;
                background-color: rgba(250, 250, 251, 0.14) !important;
              }
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:active,
              .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:active:hover {
                background-color: rgba(250, 250, 251, 0.18) !important;
              }
              EOF
              done
              {
                echo '<?xml version="1.0" encoding="UTF-8"?><gresources><gresource prefix="'$prefix'">'
                for f in $files; do echo "<file>''${f#$prefix/}</file>"; done
                echo '</gresource></gresources>'
              } > $work/theme.gresource.xml
              glib-compile-resources --sourcedir=$work --target=$res $work/theme.gresource.xml
            '';
        });
      })
    ];

    environment.etc."gdm/background.jpg".source = loginBackground;

    programs.dconf.profiles.gdm.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "purple";
          font-name = "JetBrains Mono 11";
        };
        # nixpkgs' gdm shows a NixOS logo under the user list by default.
        settings."org/gnome/login-screen" = {
          logo = "";
          fallback-logo = "";
        };
      }
    ];
  };
}
