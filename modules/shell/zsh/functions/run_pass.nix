{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1190 ''
      _run_pass() {
        command passfzf
        zle reset-prompt    # needed to avoid press enter to exit subshell
      }
    '';
  };
}
