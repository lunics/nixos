{
  flake.aspects = { aspects, ... }:{
    file-explorer = {
      includes = with aspects; [fzf zoxide yazi];

      homeManager = {
        home.sessionVariables.FILE_EXPLORER = "yazi";
      };
    };
  };
}
