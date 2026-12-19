{
  flake.aspects = {
    options.vars = { config, lib, ... }: with lib; {
      options._.nfs-server = {
        exports = mkOption {
          type    = types.listOf types.str;
          default = [];           # absolute paths, e.g. "/srv/media"
        };
        clients = mkOption {      # ips, cidrs or domains, e.g. "192.168.1.0/24", "laptop.lan", "*.lan"
          type    = types.attrsOf (types.submodule {
            options.export-options = mkOption {
              type    = types.str;
              default = config._.nfs-server.export-options;
            };
          });
          default = {};
        };
        export-options = mkOption {
          type    = types.str;
          default = "rw,sync,no_subtree_check,root_squash";
        };
        firewall = {
          sources = mkOption {
            type    = types.listOf types.str;
            default = [];         # ips or cidrs allowed on 2049/tcp, empty allows every source
          };
          ipv4 = mkOption {
            type    = types.bool;
            default = true;
          };
          ipv6 = mkOption {
            type    = types.bool;
            default = false;
          };
          net-iface = mkOption {
            type    = types.nullOr types.str;
            default = null;       # opens 2049/tcp on this interface only, null opens it on every interface
          };
        };
      };
    };
  };
}
