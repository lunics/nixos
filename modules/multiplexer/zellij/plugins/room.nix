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
    programs.zellij.plugins = with pkgs.zellijPlugins; [room];    # opened by the Alt k bind of binds.nix
  };
}
