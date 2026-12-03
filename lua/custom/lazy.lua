local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
  local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
  local revision = assert(lock["lazy.nvim"] and lock["lazy.nvim"].commit, "Missing lazy.nvim revision in " .. lockfile)

  assert(vim.fn.executable("git") == 1, "Installing lazy.nvim requires git")
  vim.fn.mkdir(vim.fs.dirname(lazypath), "p")
  local staging = assert(vim.uv.fs_mkdtemp(vim.fn.stdpath("data") .. "/lazy-bootstrap-XXXXXX"))
  local clone =
    { "git", "clone", "--filter=blob:none", "--no-checkout", "https://github.com/folke/lazy.nvim.git", staging }
  local result = vim.system(clone, { text = true }):wait()
  if result.code == 0 then
    result = vim.system({ "git", "-C", staging, "checkout", "--detach", revision }, { text = true }):wait()
  end

  if result.code ~= 0 then
    vim.fn.delete(staging, "rf")
    error("Could not install lazy.nvim at " .. revision .. ": " .. result.stderr)
  end
  local installed, err = vim.uv.fs_rename(staging, lazypath)
  if not installed then
    -- A concurrent first launch may already have installed the same revision.
    vim.fn.delete(staging, "rf")
    assert(vim.uv.fs_stat(lazypath .. "/lua/lazy/init.lua"), err)
  end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { import = "custom.plugins" },
  { import = "custom.plugins.lsp" },
}, {
  checker = { enabled = true, notify = false },
  change_detection = { notify = false },
})
