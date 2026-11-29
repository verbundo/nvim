-- Merged on top of nvim-lspconfig's jdtls defaults.
-- jdtls itself needs Java 25+; projects can still target older Java versions.
-- Points at the SDKMAN JDK explicitly (macOS `java_home` does not see SDKMAN installs).
local jdk = vim.fn.expand("~/.sdkman/candidates/java/25-zulu")

return {
  cmd_env = { JAVA_HOME = jdk },
}
