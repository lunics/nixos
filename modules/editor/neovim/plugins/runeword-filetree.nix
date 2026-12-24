{
  nixvim = { pkgs, ... }:{
    # file tree panel on the left, rewritten after the filetree of github.com/Runeword/neovim
    # source: ./runeword-filetree/lua/runeword-filetree/

    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        pname   = "runeword-filetree";
        version = "0.1.0";
        src     = ./runeword-filetree;
      })
    ];

    extraConfigLua = ''
      local filetree = require("runeword-filetree")
      filetree.setup()

      vim.keymap.set("n", "<Leader>e", filetree.toggle,                   { desc = "File tree" })
      vim.keymap.set("n", "<C-Up>",    function() filetree.step(-1) end, { desc = "Previous file of the tree, or window above" })
      vim.keymap.set("n", "<C-Down>",  function() filetree.step(1) end,  { desc = "Next file of the tree, or window below" })
    '';
  };
}
