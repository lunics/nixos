{
  nixvim = {
    plugins.commentary.enable = true;

    # extraConfigLua = ''
    #   require("vim-commentary").setup {
    #   }
    # '';
  };
}
