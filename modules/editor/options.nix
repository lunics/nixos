{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._ = {
      editor = mkOption {
        type    = types.str;
        default = "";    # set by the aspect of the editor in use, "nvim" by nixvim
      };
    };
  };
}
