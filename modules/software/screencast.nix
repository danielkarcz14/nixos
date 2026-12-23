{ ... }:
{
  # Miracast screen mirroring (e.g. Samsung TV "Screen Mirroring")
  flake.modules.nixos.software =
    { lib, pkgs, ... }:
    {
      # Hardening stops NetworkManager from receiving P2P peers
      # https://github.com/NixOS/nixpkgs/issues/599682
      networking.wireless.enableHardening = false;

      # NetworkManager gives the peer only 5 s to join the P2P group, Samsung TVs
      # need longer after WPS
      networking.networkmanager.package = pkgs.networkmanager.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/core/devices/wifi/nm-device-wifi-p2p.c \
            --replace-fail "g_timeout_add_seconds(5, disconnect_on_connection_peer_missing_cb" \
                           "g_timeout_add_seconds(30, disconnect_on_connection_peer_missing_cb"
        '';
      });

      # Don't let the wpa_supplicant udev rule restart it when the P2P group
      # interface appears, which kills the connection
      # https://github.com/NixOS/nixpkgs/issues/599681
      services.udev.extraRules = lib.mkAfter ''
        ACTION=="add|remove", SUBSYSTEM=="net", KERNEL=="p2p-*", RUN:="${pkgs.coreutils}/bin/true"
      '';

      environment.systemPackages = with pkgs; [
        gnome-network-displays
      ];

      # Device discovery used by gnome-network-displays
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      networking.firewall = {
        allowedTCPPorts = [ 7236 7250 ];
        allowedUDPPorts = [ 7236 ];
        # Wi-Fi Direct group interface created by NetworkManager (DHCP, RTSP, RTP)
        trustedInterfaces = [ "p2p-wl+" ];
      };
    };
}
