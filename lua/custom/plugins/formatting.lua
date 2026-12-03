-- Ruff can be used for lint alone. Switch formatters only for an explicit format table.
local function python_formatters(bufnr)
  for dir in vim.fs.parents(vim.api.nvim_buf_get_name(bufnr)) do
    -- Ruff gives the dotfile precedence, then ruff.toml, then pyproject.toml.
    for _, name in ipairs({ ".ruff.toml", "ruff.toml", "pyproject.toml" }) do
      local path = vim.fs.joinpath(dir, name)
      if vim.fn.filereadable(path) == 1 then
        local pyproject = name == "pyproject.toml"
        local prefix = pyproject and "tool.ruff." or ""
        local use_default = not pyproject
        for _, line in ipairs(vim.fn.readfile(path)) do
          local section = line:gsub("#.*", ""):match("^%s*%[%s*([%w_.-]+)%s*%]%s*$")
          if section == prefix .. "format" then
            return { "ruff_organize_imports", "ruff_format" }
          end
          if
            section == "tool.black"
            or section == "tool.isort"
            or section == "tool.ruff"
            or (section and vim.startswith(section, "tool.ruff."))
          then
            use_default = true
          end
        end
        if use_default then
          return { "isort", "black" }
        end
      end
    end
    if vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then
      break
    end
  end
  return { "isort", "black" }
end

return {
  "stevearc/conform.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local conform = require("conform")

    local ruff = require("conform.util").find_executable({ ".venv/bin/ruff", ".venv/Scripts/ruff.exe" }, "ruff")
    conform.setup({
      formatters = {
        ruff_organize_imports = { command = ruff },
        ruff_format = { command = ruff },
      },
      formatters_by_ft = {
        javascript = { "prettier" },
        typescript = { "prettier" },
        javascriptreact = { "prettier" },
        typescriptreact = { "prettier" },
        svelte = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        graphql = { "prettier" },
        liquid = { "prettier" },
        lua = { "stylua" },
        python = python_formatters,
      },
      format_on_save = {
        lsp_format = "fallback",
        async = false,
        timeout_ms = 1000,
      },
    })

    vim.keymap.set({ "n", "v" }, "<leader>fo", function()
      conform.format({
        lsp_format = "fallback",
        async = false,
        timeout_ms = 1000,
      })
    end, { desc = "Format file or range (in visual mode)" })
  end,
}
