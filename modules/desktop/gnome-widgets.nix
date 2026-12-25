{...}: {
  # Pixel desktop widgets for GNOME (Desktop Widgets / azclock extension),
  # measured from the reference screenshot on the laptop and scaled to each
  # host's screen so they look the same everywhere.
  flake.modules.nixos.desktop = {
    config,
    pkgs,
    ...
  }: let
    laptop = config.networking.hostName == "nixos-laptop";

    # Logical screen size: laptop 2880x1800 at GNOME's default 5/3 scale,
    # desktop 3440x1440 at 100 %. The layout below is in laptop units.
    screen =
      if laptop
      then {
        w = 1728;
        h = 1080;
      }
      else {
        w = 3440;
        h = 1440;
      };
    k = screen.h / 1080.0;
    round = x: builtins.floor (x + 0.5);

    bin = name: pkg: "${pkg}/bin/${name}";
    date = bin "date" pkgs.coreutils;
    tr = bin "tr" pkgs.coreutils;
    head = bin "head" pkgs.coreutils;
    sleep = bin "sleep" pkgs.coreutils;
    curl = bin "curl" pkgs.curl;

    orange = "#C77364";
    light = "#D38E88";
    navy = "#504D6F";
    dark = "#7A3832";

    weekdayLetter = i: ''d=$(${date} +%a); d=''${d^^}; echo ''${d:${toString i}:1}'';

    # x/y: top-left (or top-right for right = true) of the text in laptop
    # pixels; size in pt on the laptop.
    widgets = [
      {
        name = "Time";
        clock = "%H:%M";
        size = 136;
        color = orange;
        x = 37;
        y = 32;
      }
      {
        name = "Weekday 1";
        command = weekdayLetter 0;
        size = 63;
        color = light;
        x = 37;
        y = 231;
      }
      {
        name = "Weekday 2";
        command = weekdayLetter 1;
        size = 63;
        color = light;
        x = 37;
        y = 349;
      }
      {
        name = "Weekday 3";
        command = weekdayLetter 2;
        size = 63;
        color = light;
        x = 37;
        y = 467;
      }
      {
        name = "Day";
        clock = "%d";
        size = 101;
        color = orange;
        x = 191;
        y = 217;
      }
      {
        name = "Month";
        command = ''m=$(${date} +%b); echo ''${m^^}'';
        size = 63;
        color = navy;
        x = 190;
        y = 342;
      }
      {
        name = "Temperature";
        command = ''${curl} -s --max-time 10 "wttr.in/?format=%t&m" | ${tr} -d +'';
        interval = 1800000;
        size = 101;
        color = navy;
        x = 194;
        y = 445;
      }
      {
        name = "CPU and RAM";
        command = ''c1=($(${head} -1 /proc/stat)); ${sleep} 1; c2=($(${head} -1 /proc/stat)); i=$(( c2[4]-c1[4] )); t=0; for n in 1 2 3 4 5 6 7 8; do t=$(( t + c2[n]-c1[n] )); done; while read n v u; do case $n in MemTotal:) mt=$v;; MemAvailable:) ma=$v;; esac; done < /proc/meminfo; printf "CPU %02d    RAM %02d" $(( (t-i)*100/t )) $(( (mt-ma)*100/mt ))'';
        interval = 5000;
        size = 39;
        color = dark;
        right = true;
        x = 30;
        y = 871;
      }
      {
        name = "Year and Month";
        command = ''y=$(${date} +%Y); d=$(${date} -d "$y-12-31" +%j); m=$(${date} -d "$(${date} +%Y-%m-01) +1 month -1 day" +%-d); echo "YEAR $(( 10#$(${date} +%j)*100/d ))%    MONTH $(( $(${date} +%-d)*100/m ))%"'';
        interval = 600000;
        size = 23;
        color = dark;
        right = true;
        x = 20;
        y = 947;
      }
    ];

    id = prefix: w: prefix + builtins.substring 0 24 (builtins.hashString "sha256" w.name);
    base = "org/gnome/shell/extensions/azclock";
    right = w: w.right or false;
    align = w:
      if right w
      then "End"
      else "Start";
  in {
    home-manager.users.daniel = {lib, ...}: let
      gv = lib.hm.gvariant;
      # azclock stores widget/element lists as aa{sv}: [{id: <{enabled: <true>}>}]
      enabledList = ids: map (i: [(gv.mkDictionaryEntry [i (gv.mkVariant [(gv.mkDictionaryEntry ["enabled" (gv.mkVariant true)])])])]) ids;

      widgetSettings = w: let
        wid = id "w" w;
        eid = id "e" w;
        px = w.x * k;
      in {
        "${base}/widget-data/${wid}" = {
          name = w.name;
          elements = enabledList [eid];
          anchor-point =
            if right w
            then "Top_Right"
            else "Top_Left";
          location-data = builtins.toJSON {
            monitorIndex = 0;
            relativeX =
              if right w
              then 1 - px / screen.w
              else px / screen.w;
            relativeY = w.y / 1080.0;
          };
          show-background = false;
          padding = gv.mkTuple [0 0 0 0];
          spacing = 0;
          convert-old-location-done = true;
        };
        "${base}/widget-data/${wid}/element-data/${eid}" =
          {
            name = w.name;
            element-type =
              if w ? clock
              then "Digital_Clock"
              else "Command_Label";
            font-family-override = gv.mkTuple [true "Jersey 10"];
            font-size = round (w.size * k);
            font-weight = 400;
            foreground-color = w.color;
            text-align-x = align w;
            line-alignment = align w;
            shadow = gv.mkTuple [false "black" 2 2 0 4];
          }
          // (
            if w ? clock
            then {date-format = w.clock;}
            else {
              command = w.command;
              polling-interval = w.interval or 60000;
              hide-on-error = true;
            }
          );
      };
    in {
      dconf.settings =
        {
          ${base} = {
            create-initial-widget = false;
            widgets = enabledList (map (id "w") widgets);
          };
        }
        // builtins.foldl' (acc: w: acc // widgetSettings w) {} widgets;
    };
  };
}
