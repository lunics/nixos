{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # ghost: fuzzy command launcher, runs the picked command in a floating pane (prebuilt release wasm)
    ghost = pkgs.fetchurl {
      url  = "https://github.com/vdbulcke/ghost/releases/download/v0.7.1/ghost.wasm";
      hash = "sha256-uL1hAdAfvZr9181n5WDn2pr6n1R2gY/jbV9/6C0L0OA=";
    };
  in {
    # a fixed path, not programs.zellij.plugins: that one would load it at start without its shell settings;
    # the path stays the same across updates, so the permissions are not asked again
    xdg.configFile."zellij/plugins/ghost.wasm".source = ghost;
  };
}
