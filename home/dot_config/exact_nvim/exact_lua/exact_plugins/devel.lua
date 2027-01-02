local M = {}

local main_review_tabpage
local pr_review_tabpage
local review_history = setmetatable({}, { __mode = "k" })

local web_formatters = function(bufnr)
  return M.project_formatters(bufnr) or { "biome" }
end

---@module "lazy.types"
---@type LazySpec
M.spec = {
  {
    "neovim/nvim-lspconfig",
    init = function()
      vim.lsp.enable("clangd")

      vim.lsp.enable("clojure_lsp")
      -- TODO cljfmt, kondo ?

      vim.lsp.enable("gopls")
      vim.lsp.enable("golangci_lint_ls")

      vim.lsp.enable("ts_ls")
      vim.lsp.enable("biome")

      vim.lsp.enable("tombi")

      vim.lsp.enable("lua_ls")

      vim.lsp.enable("stylua")

      vim.lsp.enable("phpactor")
      -- TODO mago ?

      vim.lsp.enable("pyright")
      vim.lsp.enable("ruff")

      vim.lsp.enable("ruby_lsp")
      vim.lsp.enable("rubocop")

      vim.lsp.enable("bashls")
      vim.lsp.enable("fish_lsp")
    end,
  },
  {
    "dlyongemallo/diffview-plus.nvim",
    init = function()
      vim.opt.diffopt:append("iwhiteall")
    end,
    cmd = {
      "DiffviewOpen",
      "DiffviewToggle",
      "DiffviewFileHistory",
      "DiffviewDiffFiles",
      "DiffviewLog",
    },
    ---@module "diffview"
    ---@type DiffviewConfig.user
    opts = {
      persist_selections = { enabled = true },
      view = {
        cycle_layouts = {
          default = { "diff2_horizontal", "diff2_vertical", "diff1_inline" },
        },
      },
      keymaps = {
        view = {
          {
            "n",
            "<C-Tab>",
            function()
              M.review_current_file()
            end,
            { desc = "Mark reviewed and open next file" },
          },
          {
            "n",
            "<C-S-Tab>",
            function()
              M.undo_last_reviewed_file()
            end,
            { desc = "Undo last reviewed mark" },
          },
        },
      },
    },
    keys = {
      {
        "<leader>gD",
        "<cmd>DiffviewOpen<cr>",
        desc = "Open Git Diff / Resolve Conflicts",
      },
      {
        "<leader>gm",
        function()
          M.open_main_review()
        end,
        desc = "Open Main Branch Review",
      },
      {
        "<leader>gM",
        function()
          M.close_main_review()
        end,
        desc = "Close Main Branch Review",
      },
      {
        "<leader>gr",
        function()
          M.open_pr_review()
        end,
        desc = "Open Pull Request Review",
      },
      {
        "<leader>gR",
        function()
          M.close_pr_review()
        end,
        desc = "Close Pull Request Review",
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    ---@module "gitsigns"
    ---@type Gitsigns.Config
    opts = {}, ---@diagnostic disable-line: missing-fields
  },
  {
    "NeogitOrg/neogit",
    dependencies = {
      "dlyongemallo/diffview-plus.nvim",
      "folke/snacks.nvim",
    },
    ---@module "neogit"
    ---@type NeogitConfig
    opts = {
      integrations = {
        diffview = true,
        snacks = true,
      },
      diff_viewer = "diffview",
    },
    cmd = "Neogit",
    keys = {
      {
        "<leader>gc",
        function()
          -- UPSTREAM: neogit.action("commit", "commit") loses its async context after refreshing.
          local async = require("neogit.lib.async")
          require("neogit.lib.git").repo:dispatch_refresh({
            source = "commit_mapping",
            callback = async.void(function()
              require("neogit.popups.commit.actions").commit({
                close = function() end,
                state = { env = {} },
                get_arguments = function()
                  return {}
                end,
              })
            end),
          })
        end,
        desc = "Git Commit",
      },
      {
        "<leader>ga",
        function()
          vim.cmd.update()
          local result = vim.system({ "git", "add", "--", vim.api.nvim_buf_get_name(0) }, { text = true }):wait()
          if result.code == 0 then
            vim.notify("Staged current file")
          else
            vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
          end
        end,
        desc = "Git Stage Current File",
      },
      {
        "<leader>gu",
        function()
          local result = vim.system({ "git", "reset", "--", vim.api.nvim_buf_get_name(0) }, { text = true }):wait()
          if result.code == 0 then
            vim.notify("Unstaged current file")
          else
            vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
          end
        end,
        desc = "Git Unstage Current File",
      },
    },
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    ---@module "conform"
    ---@type conform.setupOpts
    opts = {
      default_format_opts = { lsp_format = "prefer" },
      formatters_by_ft = {
        bash = { "shfmt" },
        c = { "clang-format" },
        clojure = { "cljfmt" },
        css = web_formatters,
        fish = { "fish_indent" },
        go = { "gofmt" },
        graphql = web_formatters,
        html = web_formatters,
        javascript = web_formatters,
        javascriptreact = web_formatters,
        json = web_formatters,
        jsonc = web_formatters,
        lua = { "stylua" },
        markdown = function(bufnr)
          local formatters = M.project_formatters(bufnr) or { "rumdl", lsp_format = "never" }
          table.insert(formatters, "injected")
          return formatters
        end,
        php = { "mago" },
        python = { "ruff_format" },
        ruby = { "rubocop" },
        sh = { "shfmt" },
        typescript = web_formatters,
        typescriptreact = web_formatters,
        yaml = web_formatters,
        zsh = { "shfmt" },
      },
      formatters = {
        biome = {
          append_args = function(self, ctx)
            if vim.bo[ctx.buf].filetype == "html" and not (self.cwd and self:cwd(ctx)) then
              return { "--html-formatter-enabled=true" }
            end
            return {}
          end,
        },
        mago = {
          command = "mago",
          args = { "format", "--stdin-input" },
          cwd = function(_, ctx)
            return vim.fs.root(ctx.dirname, "mago.toml")
          end,
        },
        rubocop = {
          args = { "--enable-pending-cops", "--fix-layout", "--autocorrect", "--stderr", "--stdin", "$FILENAME" },
          exit_codes = { 0 },
        },
      },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          vim.b[bufnr].conform_format_tick_before = nil
          return
        end
        vim.b[bufnr].conform_format_tick_before = vim.api.nvim_buf_get_changedtick(bufnr)
        return { timeout_ms = 500 }
      end,
    },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

      local undo_format_group = vim.api.nvim_create_augroup("conform_disable_after_undo", { clear = true })

      vim.api.nvim_create_autocmd("BufWritePost", {
        group = undo_format_group,
        callback = function(args)
          local tick_before = vim.b[args.buf].conform_format_tick_before
          local tick_after = vim.api.nvim_buf_get_changedtick(args.buf)
          vim.b[args.buf].conform_format_tick_before = nil

          if tick_before and tick_after ~= tick_before then
            vim.b[args.buf].conform_format_undo_seq = vim.fn.undotree().seq_cur
            vim.b[args.buf].conform_format_tick_after = tick_after
          else
            vim.b[args.buf].conform_format_undo_seq = nil
            vim.b[args.buf].conform_format_tick_after = nil
          end
        end,
      })

      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
        group = undo_format_group,
        callback = function(args)
          local format_seq = vim.b[args.buf].conform_format_undo_seq
          if not format_seq then
            return
          end

          local changedtick = vim.api.nvim_buf_get_changedtick(args.buf)
          if changedtick == vim.b[args.buf].conform_format_tick_after then
            return
          end

          if vim.fn.undotree().seq_cur < format_seq then
            vim.b[args.buf].disable_autoformat = true
            vim.schedule(function()
              vim.notify("Autoformat disabled for this buffer after undo", vim.log.levels.INFO)
            end)
          end

          vim.b[args.buf].conform_format_undo_seq = nil
          vim.b[args.buf].conform_format_tick_after = nil
        end,
      })

      vim.api.nvim_create_user_command("Format", function()
        require("conform").format()
      end, { desc = "Format the current buffer without saving" })

      vim.api.nvim_create_user_command("FormatDisable", function(args)
        if args.bang then
          -- FormatDisable! disables formatting globally.
          vim.g.disable_autoformat = true
        else
          vim.b.disable_autoformat = true
        end
      end, {
        desc = "Disable autoformat-on-save",
        bang = true,
      })

      vim.api.nvim_create_user_command("FormatEnable", function()
        vim.b.disable_autoformat = false
        vim.g.disable_autoformat = false
      end, {
        desc = "Re-enable autoformat-on-save",
      })
    end,
  },
  {
    "dpezto/chezmoi-template.nvim",
    lazy = false,
    ---@module "chezmoi-template"
    ---@type chezmoi-template.Config
    opts = {
      apply = { on_save = false },
    },
  },
  {
    "romus204/tree-sitter-manager.nvim",
    cond = vim.fn.has("nvim-0.12") == 1 and vim.fn.executable("tree-sitter") == 1,
    lazy = false,
    ---@module "tree-sitter-manager"
    ---@type table
    opts = {
      ensure_installed = {
        "bash",
        "c",
        "clojure",
        "cpp",
        "css",
        "diff",
        "fish",
        "git_config",
        "git_rebase",
        "gitattributes",
        "gitcommit",
        "gitignore",
        "go",
        "gomod",
        "gosum",
        "gotmpl",
        "gowork",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "lua",
        "luadoc",
        "luap",
        "markdown",
        "markdown_inline",
        "nu",
        "php",
        "printf",
        "python",
        "query",
        "regex",
        "ruby",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "xml",
        "yaml",
      },
    },
  },
  {
    "carderne/pi-nvim",
    cmd = {
      "Pi",
      "PiPing",
      "PiSend",
      "PiSendBuffer",
      "PiSendFile",
      "PiSendSelection",
      "PiSessions",
    },
    keys = {
      {
        "<C-Space>",
        function()
          local line = vim.api.nvim_win_get_cursor(0)[1]
          require("pi-nvim.ui").open({
            selection = {
              text = vim.api.nvim_get_current_line(),
              file = vim.fn.expand("%:."),
              start_line = line,
              end_line = line,
              ft = vim.bo.filetype,
            },
          })
        end,
        mode = "n",
        desc = "Pi: send line",
      },
      {
        "<C-Space>",
        ":Pi<CR>",
        mode = "v",
        desc = "Pi: send selection",
      },
      {
        "<leader>dd",
        ":Pi<CR>",
        mode = { "n", "v" },
        desc = "Pi dialog",
      },
      {
        "<leader>df",
        ":PiSendFile<CR>",
        desc = "Pi: send file",
      },
      {
        "<leader>db",
        ":PiSendBuffer<CR>",
        desc = "Pi: send buffer",
      },
      {
        "<leader>dv",
        ":PiSendSelection<CR>",
        mode = "v",
        desc = "Pi: send selection",
      },
      {
        "<leader>ds",
        ":PiSessions<CR>",
        desc = "Pi sessions",
      },
    },
    ---@module "pi-nvim"
    ---@type pi_nvim.Config
    opts = {
      set_default_keymaps = false,
    },
    config = function(_, opts)
      local pi = require("pi-nvim")
      pi.setup(opts)
      require("config.pi").setup(pi)
    end,
  },
  {
    "folke/trouble.nvim",
    specs = {
      {
        "folke/snacks.nvim",
        opts = function(_, opts)
          return vim.tbl_deep_extend("force", opts or {}, {
            picker = {
              actions = require("trouble.sources.snacks").actions,
              win = {
                input = {
                  keys = {
                    ["<C-t>"] = { "trouble_open", mode = { "n", "i" } },
                  },
                },
              },
            },
          })
        end,
      },
    },
    ---@module "trouble"
    ---@type trouble.Config
    opts = {},
    cmd = "Trouble",
    keys = {
      {
        "<leader>D",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "Buffer Diagnostics (Trouble)",
      },
      {
        "<leader>dD",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "Workspace Diagnostics (Trouble)",
      },
    },
  },
  {
    "emrearmagan/atlas.nvim",
    cmd = "Atlas",
    ---@module "atlas"
    ---@type AtlasConfig
    opts = {
      providers = { github = {} },
      ui = { statusline = { enable = false } },
    },
    config = function(_, opts)
      opts.pulls = opts.pulls or {}
      opts.pulls.repo_config = vim.tbl_deep_extend(
        "force",
        { paths = require("config.repository").github_paths() },
        opts.pulls.repo_config or {}
      )
      require("atlas").setup(opts)
    end,
  },
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    ---@module "octo"
    ---@type OctoConfig
    opts = { ---@diagnostic disable-line: missing-fields
      picker = "snacks",
      enable_builtin = true,
    },
    keys = {},
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
      "nvim-mini/mini.icons",
    },
  },
}

function M.project_formatters(bufnr)
  local conform = require("conform")
  local nearest
  for _, name in ipairs({ "oxfmt", "prettier", "biome" }) do
    local info = conform.get_formatter_info(name, bufnr)
    if info.available and info.cwd and (not nearest or #info.cwd > #nearest.cwd) then
      nearest = info
    end
  end
  if nearest then
    return { nearest.name, lsp_format = "never" }
  end
end

function M.review_current_file()
  local view = require("diffview.lib").get_current_view()
  if not (view and view.cur_entry) then
    return
  end

  local entry = view.cur_entry
  local selections = require("diffview.api").selections
  local opts = { kind = entry.kind, view = view }
  if not selections.is_selected(entry.path, opts) then
    selections.select({ entry.path }, opts)
    review_history[view] = review_history[view] or {}
    table.insert(review_history[view], { path = entry.path, kind = entry.kind })
  end
  require("diffview.actions").select_next_entry()
end

function M.undo_last_reviewed_file()
  local view = require("diffview.lib").get_current_view()
  local history = view and review_history[view]
  local reviewed_file = history and table.remove(history)
  if not reviewed_file then
    return
  end

  require("diffview.api").selections.deselect({ reviewed_file.path }, { kind = reviewed_file.kind, view = view })
end

function M.open_main_review()
  if main_review_tabpage and vim.api.nvim_tabpage_is_valid(main_review_tabpage) then
    vim.api.nvim_set_current_tabpage(main_review_tabpage)
    return
  end

  local fetch = vim.system({ "git", "fetch", "--quiet", "origin", "main" }, { text = true }):wait()
  if fetch.code ~= 0 then
    vim.notify(vim.trim(fetch.stderr or ""), vim.log.levels.ERROR)
    return
  end

  require("diffview").open({ "origin/main...HEAD", "--imply-local" })
  local view = require("diffview.lib").get_current_view()
  if view then
    main_review_tabpage = view.tabpage
  end
end

function M.close_main_review()
  if not (main_review_tabpage and vim.api.nvim_tabpage_is_valid(main_review_tabpage)) then
    main_review_tabpage = nil
    return
  end

  if require("diffview").close(main_review_tabpage, { force = false }) then
    main_review_tabpage = nil
  end
end

function M.open_pr_review()
  if pr_review_tabpage and vim.api.nvim_tabpage_is_valid(pr_review_tabpage) then
    vim.api.nvim_set_current_tabpage(pr_review_tabpage)
    return
  end

  local pr = vim.system({ "gh", "pr", "view", "--json", "baseRefName", "--jq", ".baseRefName" }, { text = true }):wait()
  if pr.code ~= 0 then
    vim.notify(vim.trim(pr.stderr or ""), vim.log.levels.ERROR)
    return
  end

  local base_ref = vim.trim(pr.stdout or "")
  if base_ref == "" then
    vim.notify("Pull request base branch not found", vim.log.levels.ERROR)
    return
  end

  local fetch = vim.system({ "git", "fetch", "--quiet", "origin", base_ref }, { text = true }):wait()
  if fetch.code ~= 0 then
    vim.notify(vim.trim(fetch.stderr or ""), vim.log.levels.ERROR)
    return
  end

  require("diffview").open({ "origin/" .. base_ref .. "...HEAD", "--imply-local" })
  local view = require("diffview.lib").get_current_view()
  if view then
    pr_review_tabpage = view.tabpage
  end
end

function M.close_pr_review()
  if not (pr_review_tabpage and vim.api.nvim_tabpage_is_valid(pr_review_tabpage)) then
    pr_review_tabpage = nil
    return
  end

  if require("diffview").close(pr_review_tabpage, { force = false }) then
    pr_review_tabpage = nil
  end
end

return M.spec
