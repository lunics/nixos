{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # visible prompt to rename the current session, the preset Ctrl o r mode is invisible without a status bar
    session-rename = pkgs.writeShellApplication {
      name = "zellij-session-rename";
      runtimeInputs = [pkgs.fzf];
      text = ''
        current=''${ZELLIJ_SESSION_NAME:-}    # a new pane gets the current name, even after a rename
        status=0
        # no list, only the query prefilled with the current name: Enter prints it
        name=$(fzf --print-query --query "$current" < /dev/null | sed -n 1p) || status=$?
        [ "$status" -eq 130 ] && exit 0
        [ -n "$name" ] && [ "$name" != "$current" ] && zellij action rename-session "$name"
        exit 0
      '';
    };
  in {
    home.packages = [session-rename];    # run by the Alt Shift r bind of binds.nix
  };
}
