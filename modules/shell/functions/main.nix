{
  flake.aspects.functions.homeManager = { config, lib, ... }:
  let
    functions = lib.concatStringsSep "\n" (lib.attrValues config._.posix-functions);
  in {
    programs.zsh.initContent = lib.mkOrder 1190 functions;
    programs.bash.initExtra  = functions;

    home.file = {
      ".local/functions" = {
        source    = ./files;
        recursive = true;
      };
    };
  };
}
