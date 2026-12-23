{
  flake.aspects.zsh.homeManager = {
    programs.zsh.initContent = ''
      # (N-.) keeps the shell quiet when a dir is absent or holds no file
      for file in $HOME/.local/functions/*(N-.); do
        source $file
      done

      for file in $HOME/.local/functions/zsh/*(N-.); do
        source $file
      done
    '';
  };
}
