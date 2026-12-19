{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._.firewall.rules = mkOption {   # opened by the firewall aspect, the name only labels the warnings
      type = types.attrsOf (types.submodule ({ config, ... }: {
        options = {
          tcp-ports = mkOption {
            type    = types.listOf types.port;
            default = [];
          };
          udp-ports = mkOption {
            type    = types.listOf types.port;
            default = [];
          };
          sources = mkOption {
            type    = types.listOf types.str;
            default = [];         # ips or cidrs, empty allows every source
          };
          ## local addresses the ports open on (daddr), e.g. the ula fd00::10 but not the gua of the same interface,
          ## lets ipv6 open without sources while the public address stays closed, needs its rendering in firewall.nix
          # destinations = mkOption {
          #   type    = types.listOf types.str;
          #   default = [];       # empty opens the ports on every local address
          # };
          ifaces = mkOption {
            type    = types.listOf types.str;
            default = [];         # empty opens the ports on every interface
          };
          ipv4 = mkOption {
            type    = types.bool;
            default = !config.ipv6;   # a rule opened to ipv6 leaves ipv4 closed unless set
          };
          ipv6 = mkOption {
            type    = types.bool;
            default = false;
          };
        };
      }));
      default = {};
    };
  };
}
