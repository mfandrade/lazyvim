local vimpack = require("core.vimpack")

vimpack.add({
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
  }
})

