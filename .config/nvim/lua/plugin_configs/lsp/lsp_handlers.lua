local M = {}

local status_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not status_ok and vim.g.debug then
  --vim.cmd([[colorscheme delek]])
  vim.notify("Failed to load cmp_nvim_lsp\n")
end

M.global_keymaps = function()
  -- Nvim 0.11+ ships global gr* LSP defaults (grn/grr/gra/gri/grt/grx).
  -- Our buffer-local `gr` = references makes all of them (and `gr` itself)
  -- wait for 'timeoutlen'. Everything they do lives under <leader>l, so
  -- drop them. (gO = document symbols is kept; it doesn't collide.)
  for _, spec in ipairs({
    { "n", "grn" }, { "n", "grr" }, { { "n", "x" }, "gra" },
    { "n", "gri" }, { "n", "grt" }, { "n", "grx" },
  }) do
    pcall(vim.keymap.del, spec[1], spec[2])
  end

  -- Diagnostics are global (work in any buffer with diagnostics, LSP or
  -- not). They sit in the <leader>l (LSP) group; [d / ]d are bracket-nav.
  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { silent = false, desc = desc })
  end
  map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Prev Diagnostic")
  map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next Diagnostic")
  map("<leader>le", vim.diagnostic.open_float, "Diagnostics at Point")
  map("<leader>lq", vim.diagnostic.setloclist, "Buffer Diagnostics → Loclist")
  map("<leader>lQ", "<cmd>FzfxLspDiagnostics<cr>", "Workspace Diagnostics (picker)")

  local has_wk, wk = pcall(require, "which-key")
  if has_wk then
    wk.add({ { "<leader>l", group = "LSP" } })
  end
end

local function local_keymaps(bufnr)
  if vim.fn.exists("v:lua.vim.lsp.omnifunc") == 1 then
    vim.api.nvim_set_option_value("omnifunc", "v:lua.vim.lsp.omnifunc", { buf = bufnr })
  end

  local function map(lhs, rhs, desc, mode)
    vim.keymap.set(mode or { "n", "x" }, lhs, rhs, { buffer = bufnr, silent = false, desc = desc })
  end

  -- Nvim sets a buffer-local K = hover on attach (before LspAttach fires).
  -- Hover lives on <leader>lh; drop K so it keeps its 'keywordprg' meaning.
  pcall(vim.keymap.del, "n", "K", { buffer = bufnr })

  -- g-prefixed navigation
  map("gD", vim.lsp.buf.declaration, "Go to Declaration")
  map("gd", vim.lsp.buf.definition, "Go to Definition")
  map("gi", vim.lsp.buf.implementation, "Go to Implementation")
  map("gr", vim.lsp.buf.references, "References")

  -- <leader>l = LSP
  map("<leader>lh", vim.lsp.buf.hover, "Hover")
  map("<leader>lk", vim.lsp.buf.signature_help, "Signature Help")
  map("<leader>ld", vim.lsp.buf.type_definition, "Type Definition")
  map("<leader>lr", vim.lsp.buf.rename, "Rename Symbol")
  map("<leader>la", vim.lsp.buf.code_action, "Code Action")
  map("<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "Format")
  map("<leader>lA", function()
    vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
  end, "Quickfix")
  map("<leader>ls", vim.lsp.buf.document_symbol, "Document Symbols")
  map("<leader>lS", vim.lsp.buf.workspace_symbol, "Workspace Symbols")

  -- server lifecycle
  map("<leader>lR", "<cmd>lsp restart<cr>", "Restart Server")
  map("<leader>lX", function()
    for _, c in ipairs(vim.lsp.get_clients()) do c:stop() end
    vim.notify("Stopped all LSP clients")
  end, "Stop All Servers")

  -- <leader>lw = workspace
  map("<leader>lwa", vim.lsp.buf.add_workspace_folder, "Add Folder")
  map("<leader>lwr", vim.lsp.buf.remove_workspace_folder, "Remove Folder")
  map("<leader>lwl", function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, "List Folders")

  -- <leader>lt = toggles
  map("<leader>lti", function()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
    vim.notify("Inlay hints " .. (enabled and "disabled" or "enabled"))
  end, "Toggle Inlay Hints")
  map("<leader>ltl", function()
    if vim.b[bufnr].codelens_enabled == nil then
      vim.b[bufnr].codelens_enabled = true
    end
    vim.b[bufnr].codelens_enabled = not vim.b[bufnr].codelens_enabled
    if vim.b[bufnr].codelens_enabled then
      vim.lsp.codelens.refresh({ bufnr = bufnr })
      vim.notify("Code lens enabled")
    else
      vim.lsp.codelens.clear(nil, bufnr)
      vim.notify("Code lens disabled")
    end
  end, "Toggle Code Lens")
  map("<leader>ltd", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
  end, "Toggle Diagnostics")

  -- Register group labels with which-key (buffer-local). Maps themselves
  -- are set via vim.keymap.set above; which-key v3 picks up their `desc`.
  local has_wk, wk = pcall(require, "which-key")
  if has_wk then
    wk.add({
      { "<leader>lw", group = "Workspace", buffer = bufnr },
      { "<leader>lt", group = "Toggles",   buffer = bufnr },
    }, { mode = { "n", "x" } })
  end
end

-- *CLAUDE CHANGE* Belt-and-suspenders: bind LSP keymaps via LspAttach autocmd
-- in addition to the on_attach config field. This is the canonical 0.11+
-- pattern and fires reliably for every client attach (including :LspRestart),
-- regardless of how the server was configured.
vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = "UserLspKeymaps",
  callback = function(args)
    local_keymaps(args.buf)
  end,
})

M.on_attach = function(client, bufnr)
  local_keymaps(bufnr)

  --if client.server_capabilities.documentHighlightProvider then
  --	local group = vim.api.nvim_create_augroup("LspDocHighlight_" .. bufnr, { clear = true })
  --	vim.api.nvim_create_autocmd("CursorHold", {
  --		group = group,
  --		buffer = bufnr,
  --		callback = vim.lsp.buf.document_highlight,
  --	})
  --	vim.api.nvim_create_autocmd("CursorMoved", {
  --		group = group,
  --		buffer = bufnr,
  --		callback = vim.lsp.buf.clear_references,
  --	})
  --end

  --if client.server_capabilities.inlayHintProvider then
  --	vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  --end

  --if client.server_capabilities.codeLensProvider then
  --	local group = vim.api.nvim_create_augroup("LspCodeLens_" .. bufnr, { clear = true })
  --	vim.api.nvim_create_autocmd({ "CursorHold", "InsertLeave" }, {
  --		group = group,
  --		buffer = bufnr,
  --		callback = vim.lsp.codelens.refresh,
  --	})
  --end
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true -- Enable snippet support

if status_ok then
  M.capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
end

M.lsp_flags = {
  -- Allow using incremental sync for buffer edits
  allow_incremental_sync = true,
  -- Debounce didChange notifications to the server in milliseconds (default=150 in Nvim 0.7+)
  debounce_text_changes = 150,
}

M.setup = function() -- more setup things
  local sign_config_table = {
    [vim.diagnostic.severity.ERROR] = "",
    [vim.diagnostic.severity.WARN] = "",
    [vim.diagnostic.severity.HINT] = "",
    [vim.diagnostic.severity.INFO] = "",
  }

  local config = {
    -- disable virtual text
    virtual_text = false,
    -- show signs
    signs = {
      text = sign_config_table,
    },
    update_in_insert = true,
    underline = true,
    severity_sort = true,
    float = {
      focusable = false,
      style = "minimal",
      --border = "straight",
      source = "always",
      header = "",
      prefix = "",
    },
  }

  vim.diagnostic.config(config)
end

return M
