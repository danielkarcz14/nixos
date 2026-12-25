{...}: {
  flake.modules.nixos.software = {
    lib,
    pkgs,
    ...
  }: {
    networking.wireless.enableHardening = false;

    networking.networkmanager.package = pkgs.networkmanager.overrideAttrs (old: {
      postPatch =
        (old.postPatch or "")
        + ''
          substituteInPlace src/core/devices/wifi/nm-device-wifi-p2p.c \
            --replace-fail "g_timeout_add_seconds(5, disconnect_on_connection_peer_missing_cb" \
                           "g_timeout_add_seconds(30, disconnect_on_connection_peer_missing_cb"
        '';
    });

    services.udev.extraRules = lib.mkAfter ''
      ACTION=="add|remove", SUBSYSTEM=="net", KERNEL=="p2p-*", RUN:="${pkgs.coreutils}/bin/true"
    '';

    environment.systemPackages = with pkgs; [
      gnome-network-displays
    ];

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    networking.firewall = {
      allowedTCPPorts = [7236 7250];
      allowedUDPPorts = [7236];
      trustedInterfaces = ["p2p-wl+"];
    };
  };
}
