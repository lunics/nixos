{
  flake.aspects.wifi.nixos = { config, lib, ... }:
  let
    wifi = config._.ifaces.wifi or null;
  in {
    # same wifi name across the fleet, predictable names vary with the hardware, a second card would clash
    # first matching .link wins: replaces 99-default.link for the card, its MACAddressPolicy and other defaults included
    systemd.network.links."10-wifi" = lib.mkIf (wifi != null && wifi.name != "") {
      matchConfig.Type = "wlan";
      linkConfig.Name  = wifi.name;
    };
  };
}
