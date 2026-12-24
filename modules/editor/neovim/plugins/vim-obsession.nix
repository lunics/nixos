# modifies the session files to always autosave after sourcing
{
  nixvim = { pkgs, ... }:{
    extraPlugins = with pkgs.vimPlugins; [
      vim-obsession
    ];
  };
}
