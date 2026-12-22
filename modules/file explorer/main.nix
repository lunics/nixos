{
  flake.aspects = { aspects, ... }:{
    file_explorer = {
      includes = with aspects; [ fzf ];

      homeManager = {
        home.sessionVariables.FILE_EXPLORER = "yazi";
      };
    };
  };
}
