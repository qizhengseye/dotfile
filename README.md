# COOLVIM 便携配置说明

将 WezTerm、PowerShell 7、Neovim、Starship 的配置收集到 `conf` 目录，
由 `install.ps1` 安装到可自定义的目录（默认 `%USERPROFILE%\COOLVIM`）。
WezTerm 通过环境变量把配置、插件、工具目录重定向到安装目录。

## 源配置

| 安装后位置 | 来源 / 说明 |
| --- | --- |
| `%USERPROFILE%\.wezterm.lua` | 原 `~/.wezterm.lua`，保留配色、字体等设置，改为模板生成 |
| `<dir>\conf\pwsh\profile.ps1` | 原 `Documents\PowerShell\Microsoft.PowerShell_profile.ps1`，增加 `starship` 存在性判断 |
| `<dir>\conf\nvim\init.lua`、`lua\config\*.lua` | 基于原 `%LOCALAPPDATA%\nvim\init.lua` 重构，入口 + 核心配置模块 |
| `<dir>\conf\nvim\lua\plugins\*.lua` | lazy.nvim 插件规格，每个插件一个文件 |
| `<dir>\conf\nvim\lazy-lock.json` | lazy.nvim 生成的插件锁文件（首次安装插件后生成） |
| `<dir>\conf\starship\starship.toml` | 原 `D:\WezTerm\StartShip\starship.toml` |

`conf\wezterm.lua` 是带占位符的模板，安装时 `install.ps1` 会填入实际安装目录、
pwsh 路径和已安装系统工具的目录，再写到 WezTerm 默认配置位置。
如果 `%USERPROFILE%\.config\wezterm\wezterm.lua` 已存在，则更新那个文件；
否则写到 `%USERPROFILE%\.wezterm.lua`。被覆盖的文件会先备份到
`<dir>\backup\<时间戳>\`。

## 安装

```powershell
# Windows PowerShell 5.1 或 PowerShell 7 均可
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 自定义安装目录
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Dir D:\COOLVIM
```

参数：

| 参数 | 作用 |
| --- | --- |
| `-Dir <path>` | 安装目录；省略时优先使用上一次的目录，其次才是 `%USERPROFILE%\COOLVIM` |
| `-SkipTools` | 不下载缺失工具，只安装配置并检测已有工具 |
| `-SkipDevTools` | 不安装 `clangd`、WinLibs (GCC) |
| `-UpdateTools` | 重新下载 `<dir>\tools`（以及 `bin` 里的单 exe 工具）中的工具 |
| `-NoBackup` | 覆盖文件时不备份 |
| `-Proxy <url>` | 指定 GitHub API 和下载使用的代理，例如 `http://127.0.0.1:7890` |

上次使用的安装目录会保存在 `%LOCALAPPDATA%\COOLVIM\last-dir.txt`。不传 `-Dir`
时脚本读取并复用该目录；传入 `-Dir` 则覆盖安装位置并更新记录。要回到默认
目录，可显式传 `-Dir "$env:USERPROFILE\COOLVIM"`。

安装后**重启 WezTerm**。Neovim 插件由 lazy.nvim 管理，第一次启动 `nvim` 时会自动
安装 lazy.nvim 及插件（需要 `git` 和网络）；以后用 `:Lazy` 管理。

如果 WezTerm 本身也是这次下载到 `<dir>\tools\wezterm` 的，可从
`<dir>\bin\wezterm.cmd`（或 `wezterm-gui.cmd`）启动，按需自行创建快捷方式。

## 安装后目录

```
%USERPROFILE%\
  .wezterm.lua                  WezTerm 默认配置（或 .config\wezterm\wezterm.lua）
  COOLVIM\                      {dir}
    bin\                        可执行文件 / 命令 shim
    tools\                      缺失工具，按软件分目录
      pwsh\
      nvim\
      wezterm\
      git\
      clangd\
      winlibs\
    conf\
      pwsh\profile.ps1
      nvim\init.lua
      nvim\lazy-lock.json
      nvim\lua\config\
      nvim\lua\plugins\
      starship\starship.toml
    plugins\
      nvim\                     真实的 Neovim 数据目录
      nvim-data\                Junction -> plugins\nvim
        lazy\                   lazy.nvim 和它管理的插件
    state\                      XDG_STATE_HOME
    cache\
      starship\
    backup\                     被覆盖文件的备份
```

`tools` 里放的是多文件软件；单 exe 软件直接放进 `bin`。
多文件软件还会在 `bin` 里生成 `*.cmd` shim（例如 `nvim.cmd`、`wezterm.cmd`），
而工具自己的 bin 目录会被放在 `PATH` 前面，所以交互使用和程序内部调用
（如 Neovim 启动 `clangd`）都优先命中真正的 `.exe`。

## Neovim 配置结构（lazy.nvim）

`conf\nvim\` 现在是模块化结构，`init.lua` 只做入口：

```
conf/nvim/
  init.lua                  入口：options -> lazy -> keymaps -> startup
  lazy-lock.json            lazy.nvim 生成的插件锁文件
  lua/config/
    options.lua             编辑器选项、leader、COOLVIM\bin 回退
    keymaps.lua             不属于具体插件的通用按键
    lazy.lua                lazy.nvim 引导 + import plugins
    lsp.lua                 clangd、diagnostics、LSP 按键
    dashboard.lua           alpha-nvim 启动页布局
    startup.lua             启动时打开 nvim-tree + dashboard / 退出逻辑
  lua/plugins/
    blink.lua               blink.cmp（固定 1.*）
    which-key.lua           which-key（VeryLazy 加载）
    nvim-tree.lua           nvim-tree（依赖 devicons）
    fzf-lua.lua             fzf-lua + 搜索/LSP 选择器按键
    project.lua             project.nvim（依赖 fzf-lua）
    bufferline.lua          bufferline（VeryLazy 加载）
    alpha.lua               alpha-nvim（加载 dashboard.lua）
    gitsigns.lua            gitsigns（BufReadPre/BufNewFile 加载）
    treesitter.lua          nvim-treesitter（缺 CLI/编译器时不启用）
    lspconfig.lua           nvim-lspconfig（调用 config/lsp.lua）
    devicons.lua            nvim-web-devicons（按需依赖）
```

- 新增插件：在 `lua\plugins\` 下新建一个 `.lua` 文件，返回 lazy.nvim 的插件
  spec，不需要改 `init.lua`。
- 插件相关按键放在对应插件文件；通用按键放 `lua\config\keymaps.lua`；LSP
  按键放 `lua\config\lsp.lua`。
- lazy.nvim 会引导安装到 `<dir>\plugins\nvim-data\lazy\lazy.nvim`，插件也装在
  同一个 `lazy\` 目录（物理位置 `<dir>\plugins\nvim\lazy`）。
- 常用命令：`:Lazy`（管理界面）、`:Lazy sync`、`:Lazy update`、
  `:Lazy clean`、`:Lazy restore`。
- 首次启动需要 `git` 和网络；安装后 `lazy-lock.json` 会写到
  `conf\nvim\lazy-lock.json`。`install.ps1` 会递归复制整个 `conf\nvim` 目录，
  包括这个锁文件（如果存在）。
- 旧的 `vim.pack` 插件目录（`<dir>\plugins\nvim\site\pack`）切换后不再加载，
  确认 lazy 正常后可以删除。

## WezTerm 设置的环境变量

`wezterm.lua` 通过 `config.set_environment_variables` 为 pwsh 及其所有子进程设置：

| 变量 | 值 |
| --- | --- |
| `COOLVIM_HOME` | `<dir>` |
| `PATH` | 工具目录、`<dir>\bin`、系统工具目录，最后接原有 `PATH` |
| `XDG_CONFIG_HOME` | `<dir>\conf` |
| `XDG_DATA_HOME` | `<dir>\plugins` |
| `XDG_STATE_HOME` | `<dir>\state` |
| `XDG_CACHE_HOME` | `<dir>\cache` |
| `STARSHIP_CONFIG` | `<dir>\conf\starship\starship.toml` |
| `STARSHIP_CACHE` | `<dir>\cache\starship` |

`default_prog` 以如下方式启动 PowerShell：

```powershell
pwsh -NoLogo -NoProfile -NoExit -Command '. "$env:COOLVIM_HOME\conf\pwsh\profile.ps1"'
```

因此不修改 `Documents\PowerShell\Microsoft.PowerShell_profile.ps1`，WezTerm 里的
pwsh 也不会读原来的默认 profile，只读 `<dir>\conf\pwsh\profile.ps1`。
如果希望其他终端里的 pwsh 也加载同一份配置，可在你的默认 profile 里加：

```powershell
if ($env:COOLVIM_HOME) {
    . "$env:COOLVIM_HOME\conf\pwsh\profile.ps1"
}
```

注意这只加载 profile；在 WezTerm 之外还需要自己提供 `COOLVIM_HOME`、`PATH`
以及 `XDG_*` / `STARSHIP_*` 环境变量，nvim 等工具才会继续使用安装目录下的
配置和插件。

## 工具安装规则

安装脚本先查找已安装的软件：

- `PATH` 上的命令；
- 常见安装位置 / 卸载注册表项（WezTerm、Neovim、PowerShell 等）。

已找到的不下载，并把其所在目录加入 WezTerm 的 `PATH`；找不到的才下载到
`<dir>\tools` 或 `<dir>\bin`。下载来源是各项目最新 GitHub Release：

| 工具 | 目录 / 文件 | 发布仓库 |
| --- | --- | --- |
| PowerShell 7 | `tools\pwsh` | `PowerShell/PowerShell` |
| WezTerm | `tools\wezterm` | `wezterm/wezterm` |
| Neovim | `tools\nvim` | `neovim/neovim` |
| Starship | `bin\starship.exe` | `starship/starship` |
| fzf | `bin\fzf.exe` | `junegunn/fzf` |
| fd | `bin\fd.exe` | `sharkdp/fd` |
| tree-sitter CLI | `bin\tree-sitter.exe` | `tree-sitter/tree-sitter` |
| Git (MinGit) | `tools\git` | `git-for-windows/git` |
| clangd | `tools\clangd` | `clangd/clangd` |
| WinLibs GCC | `tools\winlibs` | `brechtsanders/winlibs_mingw` |

`clangd` 和 WinLibs 只在未安装时下载；使用 `-SkipDevTools` 可跳过它们。
Neovim 的 `nvim-treesitter` 需要 `tree-sitter` CLI 和 C 编译器（WinLibs 提供），
否则会保持未启用状态。

## Neovim 插件目录

WezTerm 设置 `XDG_DATA_HOME=<dir>\plugins`。Neovim 在 Windows 上会把数据目录
名加上 `-data`，即实际使用 `<dir>\plugins\nvim-data`。安装脚本会创建
`<dir>\plugins\nvim` 作为真实目录，并创建 Junction：

```
<dir>\plugins\nvim-data  ->  <dir>\plugins\nvim
```

所以插件/数据文件物理上位于要求的 `<dir>\plugins\nvim`。其他 XDG 软件的数据
目录同样位于 `<dir>\plugins\<app>`。

lazy.nvim 的插件根目录 `stdpath('data')/lazy` 因此解析为
`<dir>\plugins\nvim-data\lazy`，物理位置是 `<dir>\plugins\nvim\lazy`。

## 备注

- 安装脚本不修改系统/用户 `PATH`；工具只在 WezTerm 内通过 WezTerm 导出的
  `PATH` 生效（符合“由 WezTerm 环境变量重定向”的设计）。
- `XDG_CONFIG_HOME` 指向 `<dir>\conf`，所以其他遵循 XDG 的工具（例如 Git 的
  XDG 配置）也会从那里读取；`~/.gitconfig` 仍然正常生效。
- 如果环境变量 `WEZTERM_CONFIG_FILE` 已设置，WezTerm 会优先使用它；安装脚本
  会给出警告，需要把生成的 `.wezterm.lua` 内容放到该文件。
- Windows 上 WezTerm 还会优先加载 `wezterm.exe` 同目录下的 `wezterm.lua`
  （便携模式）；如果该文件存在，安装脚本会给出警告，需要同步或删除它。
- 首次下载工具和首次启动 nvim 安装插件都需要访问 GitHub / 网络；可用
  `-Proxy` 指定代理。
- 卸载：删除 `<dir>` 和 WezTerm 默认配置，必要时从 `<dir>\backup` 恢复原配置。
