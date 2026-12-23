-- What changed since the last commit, in the file itself: signs beside the
-- lines an agent touched, and keys to walk, preview and undo its hunks while
-- the language server still answers gd and grr.
local gitsigns = require('gitsigns')

gitsigns.setup({
  on_attach = function(buf)
    local function map(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = buf }) end

    -- In a :diffthis window ]c and [c keep their built-in meaning.
    map('n', ']c', function()
      if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gitsigns.nav_hunk('next') end
    end)
    map('n', '[c', function()
      if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gitsigns.nav_hunk('prev') end
    end)

    map('n', '<leader>hp', gitsigns.preview_hunk_inline) -- the old lines, inline
    map('n', '<leader>hr', gitsigns.reset_hunk)          -- drop this hunk
    map('x', '<leader>hr', function() gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
    map('n', '<leader>hb', function() gitsigns.blame_line({ full = true }) end)
    -- Every hunk in the repository into the quickfix list, walked with ]q.
    map('n', '<leader>hq', function() gitsigns.setqflist('all') end)
  end,
})
