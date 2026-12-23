{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1190 ''
      _run_taskfile() { 
        go-task --silent --dir $HOMELAB/scripts/taskfile $(go-task --dir $HOMELAB/scripts/taskfile -a | tr -d ' *:' | sed 1d | fzf)
        zle reset-prompt    # needed to avoid error if command cancel
      }
    '';
  };
}
