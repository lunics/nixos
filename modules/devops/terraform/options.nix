{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    # one tofu apply per entry at every switch, the attribute name names the unit terranix-<name> and its state dir
    options._.terranix = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          modules = mkOption {
            type    = types.listOf types.deferredModule;
            default = [];                               # terranix modules, the service exists only when this is not empty
          };
          plugins = mkOption {
            type    = types.functionTo (types.listOf types.package);
            default = _: [];                            # providers bundled with tofu, e.g. p: [ p.lxc_incus ]
          };
          after = mkOption {
            type    = types.listOf types.str;
            default = [];                               # extra units to start after, e.g. ["incus.service" "incus-preseed.service"]
          };
          requires = mkOption {
            type    = types.listOf types.str;
            default = [];                               # extra units required, also added to after
          };
          # env var name -> secret file path, e.g. TF_VAR_password = config.clan.core.vars.generators.<name>.files.<file>.path
          secrets = mkOption {
            type    = types.attrsOf types.str;
            default = {};
          };
        };
      });
      default = {};
    };
  };
}
