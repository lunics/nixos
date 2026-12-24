{
  nixvim = {
    # https://github.com/tpope/vim-commentary/

    plugins.commentary.enable = true;

    # extraConfigLua = ''
    #   require("vim-commentary").setup {
    #   }
    # '';
  };
}
