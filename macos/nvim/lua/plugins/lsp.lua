return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = true },
      servers = {
        gopls = {
          -- Cap the Go runtime heap for the gopls process so indexing a large
          -- codebase can't exhaust RAM and freeze the machine. GOMEMLIMIT is a
          -- soft limit: it makes the GC run harder instead of growing unbounded.
          -- 8 GiB machine -> 3 GiB ceiling. Lower to "2GiB" if it still struggles.
          cmd_env = {
            GOMEMLIMIT = "3GiB",
            GOGC = "50", -- collect more often -> lower peak memory (costs some CPU)
          },
          settings = {
            gopls = {
              -- Skip large/irrelevant subtrees so gopls loads fewer packages.
              directoryFilters = { "-vendor", "-**/testdata" },
            },
          },
        },
        pyright = {
          settings = {
            pyright = {
              disableOrganizeImports = true, -- disable pyright import sorting
            },
            python = {
              analysis = {
                typeCheckingMode = "off", -- disable type checking
                ignore = { "*" }, -- disable all diagnostics
              },
            },
          },
        },
      },
    },
  },
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim", "mfussenegger/nvim-dap-python" },
    opts = {
      stay_on_this_version = true,
      auto_refresh = true,
    },
    event = "VeryLazy", -- Optional: needed only if you want to type `:VenvSelect` without a keymapping
    keys = {
      -- Keymap to open VenvSelector to pick a venv.
      { "<leader>vs", "<cmd>VenvSelect<cr>" },
      -- Keymap to retrieve the venv from a cache (the one previously used for the same project directory).
      { "<leader>vc", "<cmd>VenvSelectCached<cr>" },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>v", desc = "+venv", mode = { "x", "n" }, icon = { icon = "🍊" } },
      },
    },
  },
}
