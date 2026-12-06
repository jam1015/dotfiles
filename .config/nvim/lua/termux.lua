-- Platform helpers for running this config under Termux (Android).
-- Termux has no C toolchain, fzf, clipboard tool, etc. by default, so plugin specs
-- use these to skip build steps / plugins whose prerequisites are missing.
local M = {}

M.is_termux = vim.env.TERMUX_VERSION ~= nil
  or (vim.env.PREFIX or ""):find("com.termux", 1, true) ~= nil

function M.has(exe)
  return vim.fn.executable(exe) == 1
end

-- true if any C compiler is available (needed to build tree-sitter parsers, fzf-native, jsregexp)
function M.has_cc()
  return M.has("cc") or M.has("clang") or M.has("gcc")
end

-- Some lspconfig servers define `cmd` as a function, so their executable can't be read
-- from the config; name it here.
local lsp_bins = {
  ts_ls = "typescript-language-server",
  jsonls = "vscode-json-language-server",
  cssls = "vscode-css-language-server",
  html = "vscode-html-language-server",
  eslint = "vscode-eslint-language-server",
  yamlls = "yaml-language-server",
}

-- true if the server's executable is on PATH
function M.lsp_available(server)
  local bin = lsp_bins[server]
  if not bin then
    local cmd = vim.lsp.config[server] and vim.lsp.config[server].cmd
    if type(cmd) ~= "table" then return true end
    bin = cmd[1]
  end
  return M.has(bin)
end

return M
