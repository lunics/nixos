{
  flake.aspects.tig.homeManager = { pkgs, ... }:{
    _.persistent-home.dirs = [ ".local/share/tig" ];    # search and command history

    home.packages = with pkgs; [ tig ];

    xdg.configFile."tig/config".text = ''
      # https://jonas.github.io/tig/doc/tigrc.5.html
      set main-view          = id commit-title:graph=v2,refs=yes
      set vertical-split     = yes                 # diff preview on the right, enter opens it
      set split-view-width   = 75%
      set line-graphics      = utf-8
      set tab-size           = 2
      set ignore-case        = smart-case
      set mouse              = yes
      set refresh-mode       = auto
      set history-size       = 500
      set horizontal-scroll  = 1%

      bind diff j scroll-line-down                 # scroll the preview instead of moving its cursor
      bind diff k scroll-line-up
      bind diff J next                             # next/previous commit of the main view
      bind diff K previous
      bind diff h scroll-left                      # overrides view-help, still on h in the main view
      bind diff l scroll-right                     # overrides view-log, still on l in the main view
    '';
  };
}
