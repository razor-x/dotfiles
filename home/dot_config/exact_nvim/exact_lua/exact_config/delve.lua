local M = {}

local extensions = {
  clojure = "clj",
  javascript = "js",
  javascriptreact = "jsx",
  markdown = "md",
  python = "py",
  ruby = "rb",
  typescript = "ts",
  typescriptreact = "tsx",
}

---@module "conform"
---@type conform.FormatterConfigOverride
M.formatter = {
  command = "fish",
  args = function(_, ctx)
    local filetype = vim.bo[ctx.buf].filetype:match("[^.]+$")
    return {
      "--no-config",
      "--command",
      'source "$argv[1]"; and format --extension "$argv[2]"',
      "--",
      M.format_source(),
      extensions[filetype] or filetype or "",
    }
  end,
  condition = function(_, ctx)
    return vim.bo[ctx.buf].buftype == ""
      and vim.bo[ctx.buf].filetype ~= ""
      and vim.fn.filereadable(M.format_source()) == 1
  end,
  cwd = function(_, ctx)
    if vim.fn.isdirectory(ctx.dirname) == 1 then
      return ctx.dirname
    end
  end,
}

function M.format_source()
  local config_home = vim.env.XDG_CONFIG_HOME
  return vim.fs.joinpath(
    config_home and config_home ~= "" and config_home or vim.fn.expand("~/.config"),
    "fish",
    "functions",
    "format.fish"
  )
end

return M
