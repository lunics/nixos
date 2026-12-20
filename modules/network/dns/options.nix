{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._.mdns.backend = mkOption {
      type    = types.enum [ "avahi" "systemd-resolved" ];
      default = "avahi";
    };
  };
}
