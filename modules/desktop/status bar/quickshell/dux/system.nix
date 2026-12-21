{ inputs, ... }:{
  flake.aspects.dux.nixos = { config, lib, ... }:
  let
    polkit-rules = builtins.readFile "${inputs.dux}/assets/polkit/dev.duxlabs.shell.rules";

    # the upstream browser-policy rule only matches /usr/bin/dms, which never exists on nixos
    fhs-path   = ''/^\/usr(\/local)?\/bin\/dms$/'';
    store-path = ''/^(\/nix\/store\/[^\/]+|\/run\/current-system\/sw|\/etc\/profiles\/per-user\/[^\/]+|\/home\/[^\/]+\/\.nix-profile)\/bin\/dms$/'';
  in {
    hardware.i2c.enable             = true;  # DDC/CI brightness on external monitors
    services.accounts-daemon.enable = true;  # profile picture

    # nixos asserts these two are mutually exclusive; tlp wins, it holds the charge thresholds
    services.power-profiles-daemon.enable = lib.mkIf (!config.services.tlp.enable) true;

    # the assert fails the build if upstream reworks the rule, instead of silently leaving it dead
    security.polkit.extraConfig = assert lib.hasInfix fhs-path polkit-rules;
      builtins.replaceStrings [fhs-path] [store-path] polkit-rules;
  };
}
