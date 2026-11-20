-- Python support comes from LazyVim's lang.python extra (pyright and ruff, see
-- lazyvim.json). Pyright pulls diagnostics when the client supports it, but it
-- keeps asking Neovim to refresh and then answers the requests Neovim cancels
-- with empty results, which arrive last and wipe its real errors. Without the
-- pull capability it pushes diagnostics (textDocument/publishDiagnostics) instead.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      pyright = {
        before_init = function(params)
          params.capabilities.textDocument.diagnostic = nil
        end,
      },
    },
  },
}
