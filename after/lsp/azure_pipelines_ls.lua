-- Merged on top of nvim-lspconfig's azure_pipelines_ls defaults.
-- By default it attaches to *every* YAML file and then rejects valid non-pipeline YAML
-- (e.g. multi-document Spring application.yaml: "Only single-document files are supported").
-- Only start it for files that look like Azure Pipelines definitions.
local function is_pipeline_file(path)
  local name = vim.fs.basename(path):lower()
  return name:match("^azure%-pipelines.*%.ya?ml$") ~= nil
    or path:find("/%.azure%-pipelines/") ~= nil
    or path:find("/%.?pipelines/") ~= nil
end

return {
  root_dir = function(bufnr, on_dir)
    local path = vim.api.nvim_buf_get_name(bufnr)
    if not is_pipeline_file(path) then
      return -- don't attach
    end
    on_dir(vim.fs.root(bufnr, { "azure-pipelines.yml", "azure-pipelines.yaml", ".git" }) or vim.fs.dirname(path))
  end,
}
