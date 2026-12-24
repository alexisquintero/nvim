local base_active = false

local function apply_linehl_highlights()
  vim.api.nvim_set_hl(0, 'GitSignsAddLn', { bg = '#192425' })
  vim.api.nvim_set_hl(0, 'GitSignsChangeLn', { bg = '#1d202e' })
end

local function git_stdout(args, cwd)
  local res = vim.system(vim.list_extend({ 'git' }, args), { cwd = cwd, text = true }):wait()
  if res.code ~= 0 or not res.stdout then return nil end
  local out = vim.trim(res.stdout)
  return out ~= '' and out or nil
end

local function detect_default_branch(cwd)
  local ref = git_stdout({ 'symbolic-ref', '--short', 'refs/remotes/origin/HEAD' }, cwd)
  if ref then return ref end
  for _, candidate in ipairs({ 'origin/main', 'origin/master', 'main', 'master' }) do
    if git_stdout({ 'rev-parse', '--verify', '--quiet', candidate }, cwd) then
      return candidate
    end
  end
  return nil
end

local function resolve_merge_base(cwd)
  local head = git_stdout({ 'rev-parse', 'HEAD' }, cwd)
  if not head then return nil, nil end

  local current = git_stdout({ 'symbolic-ref', '--short', 'HEAD' }, cwd)
  local candidates = {}
  local seen = {}

  local function add(ref)
    if ref and ref ~= current and not seen[ref] then
      seen[ref] = true
      table.insert(candidates, ref)
    end
  end

  local default = detect_default_branch(cwd)
  add(default)

  local local_branches = git_stdout({ 'for-each-ref', '--format=%(refname:short)', 'refs/heads' }, cwd)
  if local_branches then
    for _, b in ipairs(vim.split(local_branches, '\n', { trimempty = true })) do
      add(b)
    end
  end

  local best_mb, best_branch, best_dist
  for _, ref in ipairs(candidates) do
    local mb = git_stdout({ 'merge-base', 'HEAD', ref }, cwd)
    if mb and mb ~= head then
      local dist = tonumber(git_stdout({ 'rev-list', '--count', mb .. '..HEAD' }, cwd))
      if dist and (not best_dist or dist < best_dist) then
        best_mb, best_branch, best_dist = mb, ref, dist
      end
    end
  end

  if best_mb then
    return best_mb, best_branch
  end
  if default then
    return git_stdout({ 'merge-base', 'HEAD', default }, cwd), default
  end
  return nil, nil
end

local function disable_review(gs)
  gs.toggle_linehl(false)
  if base_active then
    gs.reset_base(true)
    base_active = false
    vim.notify('gitsigns: base reset to index', vim.log.levels.INFO)
  end
end

local function toggle_linehl(gs)
  if not gs.toggle_linehl() then
    disable_review(gs)
  end
end

local function toggle_branch_review(gs)
  if base_active then
    disable_review(gs)
    return
  end

  local cwd = vim.fn.expand('%:p:h')
  if cwd == '' then cwd = vim.fn.getcwd() end

  local merge_base, branch = resolve_merge_base(cwd)
  if not merge_base then
    vim.notify('gitsigns: could not resolve default branch', vim.log.levels.WARN)
    return
  end

  gs.change_base(merge_base, true)
  gs.toggle_linehl(true)
  base_active = true
  vim.notify('gitsigns: diffing against ' .. branch .. ' (merge-base)', vim.log.levels.INFO)
end

return {
  "lewis6991/gitsigns.nvim",
  opts = {
    signcolumn = false,
    on_attach = function(bufnr)
      local gs = require('gitsigns')

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      -- Navigation
      map('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal({ ']c', bang = true })
        else
          gs.nav_hunk('next')
        end
      end)

      map('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal({ '[c', bang = true })
        else
          gs.nav_hunk('prev')
        end
      end)

      -- Actions
      map('n', '<leader>hs', gs.stage_hunk)
      map('n', '<leader>hr', gs.reset_hunk)
      map('v', '<leader>hs', function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
      map('v', '<leader>hr', function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
      map('n', '<leader>hS', gs.stage_buffer)
      map('n', '<leader>hR', gs.reset_buffer)
      map('n', '<leader>hp', gs.preview_hunk)
      map('n', '<leader>hb', function() gs.blame_line({ full = true }) end)
      map('n', '<leader>tb', gs.toggle_current_line_blame)
      map('n', '<leader>tl', function() toggle_linehl(gs) end)
      map('n', '<leader>tL', function() toggle_branch_review(gs) end)
      map('n', '<leader>hd', gs.diffthis)
      map('n', '<leader>hD', function() gs.diffthis('~') end)
      map('n', '<leader>td', gs.preview_hunk_inline)

      -- Text object
      map({'o', 'x'}, 'ih', gs.select_hunk)
    end
  },
  config = function(_, opts)
    require('gitsigns').setup(opts)
    apply_linehl_highlights()
    vim.api.nvim_create_autocmd('ColorScheme', {
      group = vim.api.nvim_create_augroup('GitsignsLineHl', { clear = true }),
      callback = apply_linehl_highlights,
    })
  end,
}
