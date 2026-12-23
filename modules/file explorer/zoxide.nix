{
  flake.aspects.zoxide.homeManager = { pkgs, ... }:{
    programs.zoxide = {
      enable                   = true;
      package                  = pkgs.zoxide;
      options                  = [];      # flags passed to `zoxide init`, e.g. "--no-cmd" "--cmd cd"
      enableZshIntegration     = true;    # eval "$(zoxide init zsh)" at mkOrder 851, after compinit
      enableBashIntegration    = false;
      enableFishIntegration    = false;
      enableNushellIntegration = false;
    };

    _.persistent-home.dirs = [ ".local/share/zoxide" ];    # default _ZO_DATA_DIR
  };
}
