{
  flake.aspects.zellij.homeManager = { pkgs, ... }: {
    _.persistent-home.dirs = [ ".cache/zellij" ];    # permissions.kdl: plugin permissions granted at the prompt

    programs.zellij = {
      enable = true;
      plugins = with pkgs.zellijPlugins; [zjstatus];

      settings = {
        show_startup_tips = false;

        # sessions are saved to ~/.cache/zellij (persisted) every 60s, keep the pane text too
        serialize_pane_viewport       = true;
        scrollback_lines_to_serialize = 1000;    # 0 would dump the whole 10000-line scroll buffer of every pane

        keybinds.shared_except = {    # same block as the preset Alt binds, or the preset wins
          _args = ["locked"];
          _children = [
            ## placeholder bind, replace with real keybinds
            { bind = { _args = ["Alt n"]; NewTab = {}; }; }
            { bind = { _args = ["Alt Space"]; ToggleTab = {}; }; }    # back to the previously focused tab
          ];
        };
      };

      # tab titles only: white, the focused one in matrix green
      layouts.default = ''
        layout {
          default_tab_template {
            pane size=1 borderless=true {
              plugin location="zjstatus" {
                format_left  "{tabs}"
                format_space ""
                tab_normal   "#[fg=#ffffff] {name} "
                tab_active   "#[fg=#00ff41,bold] {name} "
              }
            }
            children
          }
        }
      '';
      attachExistingSession = true;
        # attach to the default session after being autostarted if a Zellij session already exists
        # requires shell integration to be enabled to have effect.
      exitShellOnExit = false;    # leaving zellij falls back to the parent shell

      enableZshIntegration = false;

      # settings = {
      #   on_force_close "quit"
      #   theme = "custom";
      #   themes.custom.fg = "#ffffff";
      # };
      # themes = { 
      #   dracula { 
      #     ribbon_unselected {
      #       base 0 0 0
      #       background 255 153 0
      #       emphasis_0 255 53 94
      #       emphasis_1 255 255 255
      #       emphasis_2 0 217 227
      #       emphasis_3 255 0 255
      #     };
      #   };
      # };
    };
  };
}
