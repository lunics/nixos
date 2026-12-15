{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._ = {
      docker   = mkEnableOption "";
      podman   = mkEnableOption "";
      waydroid = mkEnableOption "";

      # should be modified only from a flake.aspects.MVM-NAME.nixos._.from
      from = mkOption {       
        type    = types.str;
        default = "host";
      };
    };
  };
}
