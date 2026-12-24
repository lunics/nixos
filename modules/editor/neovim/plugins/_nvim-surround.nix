# disabled, build KO
{
  nixvim = {
    # build KO
    plugins.nvim-surround.enable = true;

    # extraConfigLua = ''
    #   require("nvim-surround").setup {
    #   }
    # '';
  };
}
