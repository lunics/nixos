{
  flake.aspects.audio.nixos = { config, lib, ... }:{
    config = lib.mkIf config._.audio {
      security.rtkit.enable      = true;
      services.pulseaudio.enable = false;

      services.pipewire = {
        enable             = true;
        audio.enable       = true;
        wireplumber.enable = true;
        pulse.enable       = true;
        alsa.enable        = true;
        alsa.support32Bit  = true;
      };

      # jack.enable is deprecated (global LD_LIBRARY_PATH), jack apps run through pw-jack instead
      environment.systemPackages = [config.services.pipewire.package.jack];
    };
  };
}
