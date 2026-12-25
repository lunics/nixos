{
  flake.aspects.librewolf.homeManager = {
    _.persistent-home.dirs = [ ".librewolf" ];

    programs.librewolf = {
      enable  = true;
      settings = {
        "webgl.disabled" = false;
        "privacy.resistFingerprinting" = false;
      };
    };
  };
}
