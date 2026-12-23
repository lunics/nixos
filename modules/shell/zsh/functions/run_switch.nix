{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1190 ''
      _run_switch() {
        local target
        target=$(print -l home-manager nixos | fzf --height 20% --reverse --no-multi --prompt 'switch> ')

        if [[ -n $target ]]; then
          [[ $target == home-manager ]] && target=hm
          command switch $target
        fi

        zle reset-prompt    # needed to avoid press enter to exit subshell
      }
    '';
  };
}
