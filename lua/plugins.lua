local vimpack = require("core.vimpack")

vimpack.add({
  { src = "nvim-treesitter/nvim-treesitter",
    on = { "FileType" },
    setup = function()
      require("core.treesitter")
    end,
  },
  { src = "neovim/nvim-lspconfig",
    on = { "FileType" },
    setup = function()
      require("core.lspconfig")
    end,
  },
  --
  { src = "xiyaowong/transparent.nvim",
    setup = function()
      require("transparent").setup({
        exclude_groups = { "CursorLine" },
      })
      vim.keymap.set("n", "<leader>T", "<cmd>TransparentToggle<CR>", { desc = "Toggle transparent" })
    end,
  },
  { src = "chrisgrieser/nvim-spider",
    keys = {
      { "w", function() require("spider").motion("w") end, { "n", "o", "x" } },
      { "e", function() require("spider").motion("e") end, { "n", "o", "x" } },
      { "b", function() require("spider").motion("b") end, { "n", "o", "x" } },
    },
  },
  { src = "nat-418/boole.nvim",
    keys = {
      { "<C-a>", "<C-a>", "n" },
      { "<C-x>", "<C-x>", "n" },
    },
    setup = function()
      require("boole").setup({
        mappings = {
          increment = "<C-a>",
          decrement = "<C-x>",
        },
        allow_caps_additions = {
          { "left", "down", "up", "right" },
        },
      })
    end
  },
  { src = "abecodes/tabout.nvim",
    keys = {
      { "<Tab>", "<Tab>", "i", "Tabout forward" },
      { "<S-Tab>", "<S-Tab>", "i", "Tabout backward" },
    },
    setup = function()
      require("tabout").setup({})
    end,
  },
  { src = "catgoose/nvim-colorizer.lua",
    on = "FileType",
    setup = function()
      require("colorizer").setup({
        user_commands = false,
        options = {
          parsers = {
            css_fn = true,
            xterm = { enable = true },
          },
          display = {
            mode = "virtualtext",
            virtualtext = { position = "after" },
          },
        },
      })
    end,
  },
  { src = "NStefan002/screenkey.nvim",
    cmd = "Screenkey",
    setup = function()
      require("screenkey").setup({
        win_opts = {
          relative = "editor",
          row = 5,
          col = vim.o.columns - 1,
          width = 30,
          height = 1,
          title = "",
        },
      })
    end,
  },
})
