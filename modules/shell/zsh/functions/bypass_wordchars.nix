{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1190 ''
      _bypass_wordchars (){
        local save_wordchars="$WORDCHARS"
        WORDCHARS=""
        zle backward-kill-word
        WORDCHARS="$save_wordchars"
      }
    '';
  };
}
