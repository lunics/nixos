{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    options._ = {
      init-multiplexer = mkOption {
        type    = types.enum ["zellij-last-session" "restore_tmux"];
        default = "restore_tmux";    # multiplexer entry point run by the terminal at startup
      };
    };
  };
}
