# disabled, build KO
{
  nixvim = {
    # build KO
    # https://github.com/kylechui/nvim-surround/

    plugins.nvim-surround.enable = true;

    # extraConfigLua = ''
    #   require("nvim-surround").setup {
    #   }
    # '';
  };
}
