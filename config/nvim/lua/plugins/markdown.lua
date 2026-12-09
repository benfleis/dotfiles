-- Markdown lint and format with one global config, shared with agents:
-- ~/.config/markdownlint/.markdownlint.yaml, ~/.config/prettier/.prettierrc.yaml
-- (dotfiles config/markdownlint, config/prettier).
local cfg = (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config"))
local mdl_config = cfg .. "/markdownlint/.markdownlint.yaml"
local prettier_config = cfg .. "/prettier/.prettierrc.yaml"

-- prettier's own lookup; a project config wins over the global fallback
local prettier_project = {
   ".prettierrc",
   ".prettierrc.json",
   ".prettierrc.yaml",
   ".prettierrc.yml",
   ".prettierrc.json5",
   ".prettierrc.js",
   ".prettierrc.cjs",
   ".prettierrc.mjs",
   ".prettierrc.toml",
   "prettier.config.js",
   "prettier.config.cjs",
   "prettier.config.mjs",
}

return {
   {
      "mfussenegger/nvim-lint",
      opts = {
         linters = {
            -- markdownlint-cli2 has no global config lookup: pass it
            ["markdownlint-cli2"] = { prepend_args = { "--config", mdl_config } },
         },
      },
   },
   {
      "stevearc/conform.nvim",
      opts = {
         formatters = {
            ["markdownlint-cli2"] = { prepend_args = { "--config", mdl_config } },
            prettier = {
               -- run where a .prettierignore or a project config is, so the ignore
               -- file applies (e.g. atc task notes ignore *.md: prettier would join
               -- their "Status:/Kind:/Parent:" field lines into one paragraph)
               cwd = require("conform.util").root_file(
                  vim.list_extend({ ".prettierignore" }, vim.deepcopy(prettier_project))
               ),
               prepend_args = function(_, ctx)
                  local found = vim.fs.find(prettier_project, { upward = true, path = ctx.dirname })
                  if #found == 0 then
                     return { "--config", prettier_config }
                  end
                  return {}
               end,
            },
         },
      },
   },
   {
      "mason-org/mason.nvim",
      opts = { ensure_installed = { "prettier" } },
   },
}
