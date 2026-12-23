{
  flake.aspects.terminal.homeManager = { config, lib, pkgs, ... }:{
    config = lib.mkIf (config._.terminal == "ghostty") {
      home.packages = with pkgs; [
        ghostty
      ];

      xdg.configFile."ghostty/config".text = ''
        font-family                    = "Ubuntu Mono:style=Regular"
        font-size                      = 26
        background-opacity             = 0.7
        background                     = #1f1f1f
        # background-blur              = 20
        mouse-hide-while-typing        = false
        shell-integration              = zsh
        window-new-tab-position        = current
        window-padding-x               = 6
        window-padding-y               = 6
        focus-follows-mouse            = false
        copy-on-select                 = true
        linux-cgroup                   = always
        desktop-notifications          = true
        # to avoid tmux interpret it as alt+h
        keybind                        = super+h=ignore
        keybind                        = alt+c=copy_to_clipboard
        keybind                        = alt+v=paste_from_clipboard
        clipboard-read                 = allow
        clipboard-write                = allow
        clipboard-paste-protection     = true
        clipboard-trim-trailing-spaces = true
        copy-on-select                 = true
        # previously restore_tmux
        initial-command                = zellij-last-session
        working-directory              = home
        auto-update                    = off
        link-url                       = true
      '';
    };
  };
}
