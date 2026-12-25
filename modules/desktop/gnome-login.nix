{...}: {
  # GDM login screen styled like the lock screen: blurred wallpaper, dark
  # style, purple accent, JetBrains Mono. GDM ignores user settings and its
  # background is hard-coded in GNOME Shell's theme, so the theme is patched
  # (gnome-shell gets built locally when it updates).
  flake.modules.nixos.desktop = {pkgs, ...}: let
    # Same look as the lock screen: blurred and slightly darkened wallpaper.
    loginBackground = pkgs.runCommand "gdm-background.jpg" {nativeBuildInputs = [pkgs.imagemagick];} ''
      magick ${./theme/gnome-wallpaper.jpg} -resize 1920x -blur 0x30 -modulate 75 -quality 92 $out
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
                background: #222226 url("file://${loginBackground}");
                background-size: cover;
                background-position: center;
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

    programs.dconf.profiles.gdm.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "purple";
          font-name = "JetBrains Mono 11";
        };
      }
    ];
  };
}
