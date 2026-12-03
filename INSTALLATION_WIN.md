## Install nvim
1. Download zip archive (here)[https://github.com/neovim/neovim/releases]
2. Extract zip somewhere and make sure this folder is in path
3. Clone (nvim.git)[https://github.com/verbundo/nvim.git] repository under %LocalAppData%\
4. Start nvim

## Install tree-sitter
1. Download zip archive (here)[https://github.com/tree-sitter/tree-sitter/releases]
2. Extract tree-sitter.exe to some folder which is in path, i.e. nvim-tools
3. Verify installation by typing command:
```powershell
tree-sitter --version
```

### Install gcc
This must be done only if cl.exe is not found (MSVC is not installed)
1. Download zip archive (here)[https://winlibs.com/]
2. Extract zip in some folder and add it to path
3. Verify installation by typing:
```powershell
gcc --version
```
4. Restart nvim

## Install rip-grep
1. Download zip archive (here)[https://github.com/BurntSushi/ripgrep/releases]
2. Extract rg.exe to some folder which is in path, i.e. nvim-tools

## Smart Git Autocompletion with posh-git (No Admin Required)
```powershell
Install-Module posh-git -Scope CurrentUser -Force
```

### Configure PowerShell as Default Terminal in init.lua
```lua
if vim.fn.has("win32") == 1 then
  -- Windows: Use PowerShell (pwsh if installed, otherwise Windows PowerShell)
  vim.opt.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  vim.opt.shellcmdflag = "-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
  vim.opt.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
  vim.opt.shellpipe = '2>&1 | %%{ "$_" } | Tee-Object %s; exit $LastExitCode'
  vim.opt.shellquote = ""
  vim.opt.shellxquote = ""
end
```

### Make sure posh-git is loaded
```
nvim $PROFILE
```
add following line:
```
Import-Module posh-git
```
