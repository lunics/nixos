{
  flake.aspects.fzf.homeManager = { lib, ... }: {
    key = "aspects/fzf";    # make the key static so the module system dedups this aspect when included by several others

    # look of every fzf through FZF_DEFAULT_OPTS, options given by an application still win over it
    programs.fzf = {
      enable                = true;     # needed for FZF_DEFAULT_OPTS, only the look is set here
      enableZshIntegration  = false;    # no Ctrl r / Ctrl t / Alt c widgets
      enableBashIntegration = false;
      enableFishIntegration = false;
      defaultOptions = ["--reverse" "--border rounded" "--prompt '> '" "--gutter ' '" "--no-scrollbar" "--pointer ''"];
      colors = lib.mapAttrs (_: lib.mkForce) {    # win over the stylix fzf target, it keeps the other colors
        bg          = "-1";         # transparent popup, the terminal background shows through
        "bg+"       = "-1";         # no background on the current line
        selected-bg = "-1";         # nor on the lines marked in multi-select
        gutter      = "-1";
        "fg+"       = "#00ff41";    # matrix green current line, the only marker since the pointer is empty
        "hl+"       = "#00ff41";
      };

      # defaultCommand = "fd --type f";
      # defaultOptions = [ "--layout reverse" "--height 40%" "--border" ];
      # tmux.shellIntegrationOptions = [ "-d 40%" ];
      # colors = ''
      # {
      #   bg    = "#1e1e1e";
      #   "bg+" = "#1e1e1e";
      #   fg    = "#d4d4d4";
      #   "fg+" = "#d4d4d4";
      # }
      # '';
      #
      # fileWidgetCommand
      # fileWidgetOptions
      # changeDirWidgetCommand
      # changeDirWidgetOptions
      # historyWidgetOptions
    };
  };
}
