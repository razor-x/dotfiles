local M = {}

---@module "lazy.types"
---@type LazySpec
M.spec = {
  {
    "folke/snacks.nvim",
    ---@module "snacks"
    ---@type snacks.Config
    opts = {
      picker = {
        win = {
          input = {
            keys = {
              -- UPSTREAM: The default bind for C-c only closes from insert mode.
              ["<C-c>"] = { "close", mode = { "n", "i" } },
              ["<C-CR>"] = { "qflist", mode = { "i", "n" } },
              ["<c-p>"] = { "history_back", mode = { "i", "n" } },
              ["<c-n>"] = { "history_forward", mode = { "i", "n" } },
              ["<c-g>"] = false,
              ["<c-g>g"] = { "toggle_live", mode = { "i", "n" }, desc = "Toggle Live" },
              ["<a-d>"] = false,
              ["<a-f>"] = false,
              ["<a-h>"] = false,
              ["<a-i>"] = false,
              ["<a-r>"] = false,
              ["<a-m>"] = false,
              ["<a-p>"] = false,
              ["<a-w>"] = false,
              ["<c-g>d"] = { "inspect", mode = { "n", "i" }, desc = "Inspect" },
              ["<c-g>f"] = { "toggle_follow", mode = { "i", "n" }, desc = "Toggle Follow" },
              ["<c-g>h"] = { "toggle_hidden", mode = { "i", "n" }, desc = "Toggle Hidden" },
              ["<c-g>i"] = { "toggle_ignored", mode = { "i", "n" }, desc = "Toggle Ignored" },
              ["<c-g>r"] = { "toggle_regex", mode = { "i", "n" }, desc = "Toggle Regex" },
              ["<c-g>m"] = { "toggle_maximize", mode = { "i", "n" }, desc = "Toggle Maximize" },
              ["<c-g>p"] = { "toggle_preview", mode = { "i", "n" }, desc = "Toggle Preview" },
              ["<c-g>w"] = { "cycle_win", mode = { "i", "n" }, desc = "Cycle Window" },
            },
          },
          list = {
            keys = {
              ["<C-CR>"] = "qflist",
              ["<c-p>"] = "history_back",
              ["<c-n>"] = "history_forward",
              ["<c-g>"] = false,
              ["<c-g>g"] = { "print_path", desc = "Print Path" },
              ["<a-d>"] = false,
              ["<a-f>"] = false,
              ["<a-h>"] = false,
              ["<a-i>"] = false,
              ["<a-m>"] = false,
              ["<a-p>"] = false,
              ["<a-w>"] = false,
              ["<c-g>d"] = { "inspect", desc = "Inspect" },
              ["<c-g>f"] = { "toggle_follow", desc = "Toggle Follow" },
              ["<c-g>h"] = { "toggle_hidden", desc = "Toggle Hidden" },
              ["<c-g>i"] = { "toggle_ignored", desc = "Toggle Ignored" },
              ["<c-g>m"] = { "toggle_maximize", desc = "Toggle Maximize" },
              ["<c-g>p"] = { "toggle_preview", desc = "Toggle Preview" },
              ["<c-g>w"] = { "cycle_win", desc = "Cycle Window" },
            },
          },
          preview = {
            keys = {
              ["<a-w>"] = false,
              ["<c-g>w"] = { "cycle_win", desc = "Cycle Window" },
            },
          },
        },
        sources = {
          files = {
            hidden = true,
          },
          grep = {
            hidden = true,
          },
          explorer = {
            hidden = true,
            win = {
              input = {
                keys = {
                  ["<Esc>"] = false,
                },
              },
              list = {
                keys = {
                  ["<Esc>"] = false,
                },
              },
            },
          },
        },
      },
      explorer = {},
    },
    keys = {
      {
        "<C-f><C-g>",
        function()
          local buf = vim.api.nvim_get_current_buf()
          local row, col = unpack(vim.api.nvim_win_get_cursor(0))
          Snacks.picker.files({
            confirm = function(picker, item)
              picker:close()
              vim.schedule(function()
                if item then
                  vim.api.nvim_buf_set_text(buf, row - 1, col, row - 1, col, { vim.fn.fnamemodify(item.file, ":.") })
                end
                vim.cmd.startinsert()
              end)
            end,
          })
        end,
        mode = "i",
        desc = "Insert File Path",
      },
      -- Top Pickers & Explorer
      {
        "<leader>e",
        function()
          Snacks.picker.git_files()
        end,
        desc = "Find Git Files",
      },
      {
        "<leader>b",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>a",
        function()
          Snacks.picker.grep()
        end,
        desc = "Grep",
      },
      {
        "<leader>cn",
        function()
          Snacks.picker.notifications()
        end,
        desc = "Notification History",
      },
      {
        "<leader>i",
        function()
          local explorer = Snacks.explorer.reveal()
          if explorer then
            explorer:focus()
          end
        end,
        desc = "Reveal In File Explorer",
      },
      {
        "<leader>I",
        function()
          for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
            picker:close()
          end
        end,
        desc = "Close File Explorer",
      },
      -- find
      {
        "<leader>fb",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>fc",
        function()
          Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
        end,
        desc = "Find Config File",
      },
      {
        "<leader>ff",
        function()
          Snacks.picker.files()
        end,
        desc = "Find Files",
      },
      {
        "<leader>fs",
        function()
          Snacks.picker.smart()
        end,
        desc = "Smart Find Files",
      },
      {
        "<leader>fg",
        function()
          Snacks.picker.git_files()
        end,
        desc = "Find Git Files",
      },
      {
        "<leader>fp",
        function()
          Snacks.picker.projects()
        end,
        desc = "Projects",
      },
      {
        "<leader>fr",
        function()
          Snacks.picker.recent()
        end,
        desc = "Recent",
      },
      {
        "<leader>fz",
        function()
          Snacks.picker.zoxide()
        end,
        desc = "Zoxide Directories",
      },
      {
        "<leader>Z",
        function()
          Snacks.picker.spelling()
        end,
        desc = "Spelling Suggestions",
      },
      -- git
      {
        "<leader>gb",
        function()
          Snacks.picker.git_branches()
        end,
        desc = "Git Branches",
      },
      {
        "<leader>gl",
        function()
          Snacks.picker.git_log()
        end,
        desc = "Git Log",
      },
      {
        "<leader>gL",
        function()
          Snacks.picker.git_log_line()
        end,
        desc = "Git Log Line",
      },
      {
        "<leader>gs",
        function()
          Snacks.picker.git_status()
        end,
        desc = "Git Status",
      },
      {
        "<leader>gS",
        function()
          Snacks.picker.git_stash()
        end,
        desc = "Git Stash",
      },
      {
        "<leader>gd",
        function()
          Snacks.picker.git_diff()
        end,
        desc = "Git Diff (Hunks)",
      },
      {
        "<leader>gf",
        function()
          Snacks.picker.git_log_file()
        end,
        desc = "Git Log File",
      },
      -- gh
      {
        "<leader>gi",
        function()
          Snacks.picker.gh_issue()
        end,
        desc = "GitHub Issues (open)",
      },
      {
        "<leader>gI",
        function()
          Snacks.picker.gh_issue({ state = "all" })
        end,
        desc = "GitHub Issues (all)",
      },
      {
        "<leader>gp",
        function()
          Snacks.picker.gh_pr()
        end,
        desc = "GitHub Pull Requests (open)",
      },
      {
        "<leader>gP",
        function()
          Snacks.picker.gh_pr({ state = "all" })
        end,
        desc = "GitHub Pull Requests (all)",
      },
      -- Grep
      {
        "<leader>fl",
        function()
          Snacks.picker.lines()
        end,
        desc = "Buffer Lines",
      },
      {
        "<leader>A",
        function()
          Snacks.picker.grep_buffers()
        end,
        desc = "Grep Open Buffers",
      },
      {
        "<leader>cg",
        function()
          Snacks.picker.grep()
        end,
        desc = "Grep",
      },
      {
        "<leader>cw",
        function()
          Snacks.picker.grep_word()
        end,
        desc = "Visual selection or word",
        mode = { "n", "x" },
      },
      -- search
      {
        '<leader>c"',
        function()
          Snacks.picker.registers()
        end,
        desc = "Registers",
      },
      {
        "<leader>c/",
        function()
          Snacks.picker.search_history()
        end,
        desc = "Search History",
      },
      {
        "<leader>ta",
        function()
          Snacks.picker.autocmds()
        end,
        desc = "Autocmds",
      },
      {
        "<leader>cc",
        function()
          Snacks.picker.command_history()
        end,
        desc = "Command History",
      },
      {
        "<leader>tc",
        function()
          Snacks.picker.commands()
        end,
        desc = "Commands",
      },
      {
        "<leader>dc",
        function()
          Snacks.picker.diagnostics()
        end,
        desc = "Diagnostics",
      },
      {
        "<leader>dC",
        function()
          Snacks.picker.diagnostics_buffer()
        end,
        desc = "Buffer Diagnostics",
      },
      {
        "<leader>th",
        function()
          Snacks.picker.help()
        end,
        desc = "Help Pages",
      },
      {
        "<leader>ti",
        function()
          Snacks.picker.highlights()
        end,
        desc = "Highlights",
      },
      {
        "<leader>di",
        function()
          Snacks.picker.icons()
        end,
        desc = "Icons",
      },
      {
        "<leader>cj",
        function()
          Snacks.picker.jumps()
        end,
        desc = "Jumps",
      },
      {
        "<leader>tk",
        function()
          Snacks.picker.keymaps()
        end,
        desc = "Keymaps",
      },
      {
        "<leader>cl",
        function()
          Snacks.picker.loclist()
        end,
        desc = "Location List",
      },
      {
        "<leader>cm",
        function()
          Snacks.picker.marks()
        end,
        desc = "Marks",
      },
      {
        "<leader>tm",
        function()
          Snacks.picker.man()
        end,
        desc = "Man Pages",
      },
      {
        "<leader>tp",
        function()
          local has_dotfiles, dotfiles = pcall(require, "dotfiles")
          Snacks.picker.lazy({
            transform = has_dotfiles and function(item)
              item.file = vim.fs.joinpath(dotfiles.config_dir, "exact_lua", "exact_plugins", vim.fs.basename(item.file))
              return item
            end or nil,
          })
        end,
        desc = "Search for Plugin Spec",
      },
      {
        "<leader>cq",
        function()
          Snacks.picker.qflist()
        end,
        desc = "Quickfix List",
      },
      {
        "<leader>cr",
        function()
          Snacks.picker.resume()
        end,
        desc = "Resume",
      },
      {
        "<leader>cu",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo History",
      },
      {
        "<leader>tt",
        function()
          local items = {}
          for _, name in ipairs(require("milli").list()) do
            items[#items + 1] = { command = "MilliPreview", name = name, text = "preview  " .. name }
          end
          for _, name in ipairs(require("milli.runtime").SHADERS) do
            items[#items + 1] = { command = "MilliShader", name = name, text = "shader   " .. name }
          end
          Snacks.picker.pick({
            items = items,
            title = "Milli",
            format = "text",
            preview = "none",
            confirm = function(picker, item)
              picker:close()
              if item then
                vim.schedule(function()
                  vim.api.nvim_cmd({ cmd = item.command, args = { item.name } }, {})
                end)
              end
            end,
          })
        end,
        desc = "Milli",
      },
      {
        "<leader>tT",
        function()
          Snacks.picker.colorschemes()
        end,
        desc = "Colorschemes",
      },
      -- LSP
      {
        "gd",
        function()
          Snacks.picker.lsp_definitions()
        end,
        desc = "Goto Definition",
      },
      {
        "gD",
        function()
          Snacks.picker.lsp_declarations()
        end,
        desc = "Goto Declaration",
      },
      {
        "gr",
        function()
          Snacks.picker.lsp_references()
        end,
        nowait = true,
        desc = "References",
      },
      {
        "gI",
        function()
          Snacks.picker.lsp_implementations()
        end,
        desc = "Goto Implementation",
      },
      {
        "gy",
        function()
          Snacks.picker.lsp_type_definitions()
        end,
        desc = "Goto T[y]pe Definition",
      },
      {
        "gai",
        function()
          Snacks.picker.lsp_incoming_calls()
        end,
        desc = "C[a]lls Incoming",
      },
      {
        "gao",
        function()
          Snacks.picker.lsp_outgoing_calls()
        end,
        desc = "C[a]lls Outgoing",
      },
      {
        "<leader>dl",
        function()
          Snacks.picker.lsp_symbols()
        end,
        desc = "LSP Symbols",
      },
      {
        "<leader>dL",
        function()
          Snacks.picker.lsp_workspace_symbols()
        end,
        desc = "LSP Workspace Symbols",
      },
    },
  },
  {
    "nvim-mini/mini.visits",
    opts = {},
    keys = {
      {
        "<leader>F",
        function()
          require("mini.visits").select_path()
        end,
        desc = "Select Visited File",
      },
    },
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
    keys = {
      {
        "<leader>rr",
        function()
          local harpoon = require("harpoon")
          harpoon.ui:toggle_quick_menu(harpoon:list())
        end,
        desc = "Harpoon List",
      },
      {
        "<leader>rh",
        function()
          require("harpoon"):list():select(1)
        end,
        desc = "Harpoon File 1",
      },
      {
        "<leader>rj",
        function()
          require("harpoon"):list():select(2)
        end,
        desc = "Harpoon File 2",
      },
      {
        "<leader>rk",
        function()
          require("harpoon"):list():select(3)
        end,
        desc = "Harpoon File 3",
      },
      {
        "<leader>rl",
        function()
          require("harpoon"):list():select(4)
        end,
        desc = "Harpoon File 4",
      },
      {
        "<leader>Rh",
        function()
          require("harpoon"):list():replace_at(1)
        end,
        desc = "Set Harpoon File 1",
      },
      {
        "<leader>Rj",
        function()
          require("harpoon"):list():replace_at(2)
        end,
        desc = "Set Harpoon File 2",
      },
      {
        "<leader>Rk",
        function()
          require("harpoon"):list():replace_at(3)
        end,
        desc = "Set Harpoon File 3",
      },
      {
        "<leader>Rl",
        function()
          require("harpoon"):list():replace_at(4)
        end,
        desc = "Set Harpoon File 4",
      },
    },
  },
}

return M.spec
