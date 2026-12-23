{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._ = {
      posix-functions = mkOption {
        type    = types.attrsOf types.lines;    # name -> function body, sourced by bash and zsh
        default = {};
      };
    };
  };
}
