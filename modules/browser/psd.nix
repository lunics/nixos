{
  flake.aspects.psd.homeManager = {
    services.psd = {        # profile-sync-daemon (psd). move browser profils in RAM
      enable      = true;   # replaced by manual sync profile
      browsers    = [ 
        "zen-twilight"
        "firefox"
        "google-chrome"
      ];
      resyncTimer = "1h";   # time to wait before syncing browser profiles back to the disk
      useBackup   = true;   # enable the crash recovery feature
      backupLimit = 5;
    };
  };
}
