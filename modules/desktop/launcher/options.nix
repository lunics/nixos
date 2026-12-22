{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._.launcher-cmd = mkOption {
      type    = types.str;
      default = "";
    };
  };
}
