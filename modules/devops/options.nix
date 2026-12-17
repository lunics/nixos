{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._ = {
      mise      = mkEnableOption "";
    };
  };
}
