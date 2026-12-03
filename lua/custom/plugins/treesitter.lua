return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  -- Pinned: `main` is a rolling dev branch with no releases, so :Lazy update
  -- can pull breaking API changes. Bump this commit deliberately (and keep it
  -- in sync with nvim-treesitter-textobjects), then re-test before committing.
  commit = "4916d6592ede8c07973490d9322f187e07dfefac",
  lazy = false, -- main branch does not support lazy-loading
  build = ":TSUpdate",
  dependencies = {
    "windwp/nvim-ts-autotag",
  },
  config = function()
    local ensure_installed = {
      "json",
      "javascript",
      "typescript",
      "tsx",
      "yaml",
      "html",
      "css",
      "prisma",
      "markdown",
      "markdown_inline",
      "svelte",
      "graphql",
      "python",
      "bash",
      "lua",
      "vim",
      "dockerfile",
      "gitignore",
      "query",
      "vimdoc",
      "c",
    }

    local function attach(buf)
      local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
      if not vim.list_contains(ensure_installed, lang) or not pcall(vim.treesitter.start, buf, lang) then
        return
      end
      if vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        attach(ev.buf)
      end,
    })

    local treesitter = require("nvim-treesitter")
    local installed = treesitter.get_installed("parsers")
    local missing = vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, ensure_installed)
    if #missing > 0 then
      -- Files opened during first-time installation have already fired FileType.
      treesitter.install(missing):await(vim.schedule_wrap(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if
            vim.api.nvim_buf_is_loaded(buf)
            and vim.list_contains(missing, vim.treesitter.language.get_lang(vim.bo[buf].filetype))
          then
            attach(buf)
          end
        end
      end))
    end

    require("nvim-ts-autotag").setup()

    vim.keymap.set({ "n", "x" }, "<C-space>", function()
      vim.treesitter.select("parent", vim.v.count1)
    end, { desc = "TS: grow selection" })
    vim.keymap.set("x", "<BS>", function()
      vim.treesitter.select("child", vim.v.count1)
    end, { desc = "TS: shrink selection" })
  end,
}
