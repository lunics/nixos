{
  ## commented out for now: the patched room leaves the binary cache and is rebuilt on each toolchain update
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  # let
  #   # room moves down with Ctrl n only, add Ctrl j next to it (Ctrl k already moves up)
  #   room = pkgs.zellijPlugins.wrapper "room" (pkgs.zellijPlugins.room.unwrapped.overrideAttrs {
  #     postPatch = ''
  #       substituteInPlace src/main.rs --replace-fail \
  #         "BareKey::Char('n') if" "BareKey::Char('j') | BareKey::Char('n') if"
  #     '';
  #   });
  # in
  {
    programs.zellij = {
      plugins = with pkgs.zellijPlugins; [room];

      # appended to the shared_except "locked" binds of main.nix, _args stays there or it is concatenated twice
      settings.keybinds.shared_except._children = [
        # fuzzy tab switcher, replaces the preset Alt k focus up (Alt Up still does it)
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
      ];
    };
  };
}
