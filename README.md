# termdeck

`termdeck` 是一个轻量的终端任务工作台，适用于 iTerm2、Ghostty，以及任何可以运行 `tmux` 的终端。

它把多个彼此独立的终端任务放在同一个窗口里展示。每个任务都有自己的 pane，可以自由调整大小，并且 pane 顶部会显示：

- pane 编号
- 当前工作目录
- 当前会话摘要

实现方式很克制：一个 Bash 脚本，加上 `tmux`。没有 Electron，没有常驻后端，也不依赖 Go/Rust/Node 等运行时，因此内存占用很低。

## 功能

- 单窗口展示多个 terminal 任务。
- 每个 pane 都是独立 shell 或独立命令。
- 支持鼠标拖动调整 pane 大小，也支持原生 tmux resize 快捷键。
- 内置常用布局模板：
  - `grid`：四宫格
  - `h2`：左右双格
  - `v2`：上下双格
  - `single`：单 pane
  - `main`：主 pane 加侧边 pane
- 每个 terminal 顶部显示当前目录和会话摘要。
- 支持通过命令行参数或任务文件批量启动多个任务。

## 安装要求

- macOS 或 Linux
- Bash
- tmux 3.x

macOS 安装 tmux：

```sh
brew install tmux
```

## 安装

在仓库目录执行：

```sh
./install.sh
```

默认安装到：

```text
~/.local/bin/termdeck
```

如果 `~/.local/bin` 不在 `PATH` 中，把下面这行加入你的 shell 配置：

```sh
export PATH="$HOME/.local/bin:$PATH"
```

也可以指定安装目录：

```sh
PREFIX=/usr/local ./install.sh
```

## 快速开始

打开 iTerm2 或 Ghostty，然后运行：

```sh
termdeck start work --layout grid
```

这会创建一个名为 `work` 的四宫格终端工作台。

启动带任务的工作台：

```sh
termdeck start app --layout grid \
  --task 'API|~/code/app|npm run dev' \
  --task 'Tests|~/code/app|npm test -- --watch' \
  --task 'Logs|~/code/app|tail -f log/app.log' \
  --task 'Shell|~/code/app|'
```

任务格式：

```text
摘要|工作目录|命令
```

如果命令为空，则打开一个交互式 shell。

## 任务文件

可以创建一个任务文件，例如 `deck.termdeck`：

```text
API|~/code/app|npm run dev
Tests|~/code/app|npm test -- --watch
Logs|~/code/app|tail -f log/app.log
Shell|~/code/app|
```

启动：

```sh
termdeck start app --layout grid --file deck.termdeck
```

空行和以 `#` 开头的行会被忽略。

## 常用命令

```sh
termdeck start [name] [options]
termdeck attach [name]
termdeck layout [name] <grid|h2|v2|single|main>
termdeck summary [--target target] <text>
termdeck list [name]
termdeck kill <name>
termdeck doctor
```

示例：

```sh
# 连接到已有工作台
termdeck attach app

# 把已有工作台切换成上下双格
termdeck layout app v2

# 在当前 pane 内更新摘要
termdeck summary '正在排查 websocket 重连'

# 从外部更新指定 pane 的摘要
termdeck summary --target app:0.1 '测试 watcher'

# 查看所有 pane 的目录、摘要和当前命令
termdeck list
```

## 调整 pane 大小

`termdeck` 默认开启 tmux 鼠标支持，因此可以在 iTerm2 或 Ghostty 中直接拖动 pane 边框。

也可以使用 tmux 原生命令：

```text
prefix + arrow keys
prefix + : resize-pane -L 10
prefix + : resize-pane -R 10
prefix + : resize-pane -U 5
prefix + : resize-pane -D 5
```

默认 tmux prefix 是 `Ctrl-b`。

## 为什么基于 tmux

终端模拟、PTY、shell 生命周期、滚动历史、复制模式、鼠标事件和窗口 resize 都很复杂。`termdeck` 不重新实现这些底层能力，而是复用 tmux 的成熟能力，再加一层很小的任务编排：

- 创建固定模板布局
- 为每个 pane 设置工作目录
- 为每个 pane 设置摘要
- 提供统一的启动、连接、切换布局和列表命令

这样可以保持工具简单、稳定，并且非常省内存。

## 开发

运行 smoke test：

```sh
./tests/smoke.sh
```

测试会使用隔离的 tmux server，不会影响你平时使用的 tmux session。

## 许可证

MIT
