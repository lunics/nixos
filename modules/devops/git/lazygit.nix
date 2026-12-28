{
  flake.aspects.lazygit.homeManager = { config, ... }:{
    _.persistent-home.dirs = [ ".local/state/lazygit" ];    # recent repositories

    home.file."${config.xdg.configHome}/lazygit/config.yml".force = true;

    programs.lazygit = {
      enable  = true;
      settings = {
        git.autoFetch = false;
        # git.commit.signOff = true;
        disableStartupPopups = true;
        # reporting = "off";
        # startupPopupVersion = 1;
      };
    };
  };
}
