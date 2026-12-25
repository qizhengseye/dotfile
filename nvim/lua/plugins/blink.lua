-- blink.cmp v1 completion. Pinned to 1.* so the prebuilt Rust fuzzy matcher
-- can be downloaded; v2 still has breaking changes.

return {
  'saghen/blink.cmp',
  version = '1.*',
  main = 'blink.cmp',
  opts = {
    keymap = { preset = 'default' },

    -- Only show documentation when requested (less UI work per keystroke).
    completion = {
      documentation = { auto_show = false },
    },

    -- clangd is the completion source that matters; no buffer source.
    sources = {
      default = { 'lsp', 'path', 'snippets' },
    },

    -- Use the prebuilt Rust fuzzy matcher; fall back to Lua if unavailable.
    fuzzy = { implementation = 'prefer_rust_with_warning' },
  },
  opts_extend = { 'sources.default' },
}
