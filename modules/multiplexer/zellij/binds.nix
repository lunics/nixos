{
  flake.aspects.zellij.homeManager = {
    programs.zellij.settings.keybinds.shared_except = {    # same block as the preset Alt binds, or the preset wins
      _args = ["locked"];
      _children = [
        ## placeholder bind, replace with real keybinds
        { bind = { _args = ["Alt n"]; NewTab = {}; }; }
        { bind = { _args = ["Alt Space"]; ToggleTab = {}; }; }    # back to the previously focused tab
        # fuzzy tab switcher (plugins/room.nix), replaces the preset Alt k focus up (Alt Up still does it)
        { bind = {
            _args = ["Alt k"];
            LaunchOrFocusPlugin = {
              _args = ["room"];
              floating = true;
              ignore_case = true;
              quick_jump  = true;    # a digit jumps to that tab instead of filtering
            };
          };
        }
        # fzf session switcher (plugins/sessions-fzf.nix) in a floating pane
        { bind = {
            _args = ["Alt s"];
            Run = {
              _args = ["zellij-sessions-fzf"];    # installed by plugins/sessions-fzf.nix, found on PATH
              floating = true;
              borderless = true;    # no zellij frame nor title, fzf draws its own border
              close_on_exit = true;
            };
          };
        }
      ];
    };
  };
}
