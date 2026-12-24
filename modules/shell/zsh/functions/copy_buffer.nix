{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1190 ''
      _copy_buffer() {
        print -rn -- "$BUFFER" | wl-copy    # -n: no trailing newline, it would run the pasted command
        zle -M "copied to clipboard"
      }
    '';
  };
}
