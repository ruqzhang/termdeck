# termdeck

`termdeck` is a tiny terminal task deck for iTerm2, Ghostty, and any terminal
that can run `tmux`.

It keeps multiple independent terminal tasks in one window, with resizable panes,
common page templates, and a title bar above every pane showing:

- pane index
- current working directory
- a short session summary

The implementation is intentionally small: one Bash script on top of `tmux`.
There is no Electron app, no daemon, and no language runtime to keep in memory.

## Features

- Single-window multi-terminal workspace.
- Independent shells and commands in every pane.
- Resizable panes through tmux mouse support or tmux key bindings.
- Built-in templates:
  - `grid`: 2x2 four-pane layout
  - `h2`: left/right split
  - `v2`: top/bottom split
  - `single`: one pane
  - `main`: main pane plus side panes
- Dynamic pane top border with current directory and summary.
- Repeatable task specs or a simple task file.

## Requirements

- macOS or Linux
- Bash
- tmux 3.x

On macOS:

```sh
brew install tmux
```

## Install

From this repository:

```sh
./install.sh
```

By default this installs to `~/.local/bin/termdeck`. Make sure that directory is
on your `PATH`.

To install somewhere else:

```sh
PREFIX=/usr/local ./install.sh
```

## Quick Start

Open iTerm2 or Ghostty, then run:

```sh
termdeck start work --layout grid
```

This creates one tmux session named `work` with a four-pane layout.

Start a task deck with commands:

```sh
termdeck start app --layout grid \
  --task 'API|~/code/app|npm run dev' \
  --task 'Tests|~/code/app|npm test -- --watch' \
  --task 'Logs|~/code/app|tail -f log/app.log' \
  --task 'Shell|~/code/app|'
```

Task format:

```text
summary|working-directory|command
```

If command is empty, the pane opens an interactive shell.

## Task Files

Create a file such as `deck.termdeck`:

```text
API|~/code/app|npm run dev
Tests|~/code/app|npm test -- --watch
Logs|~/code/app|tail -f log/app.log
Shell|~/code/app|
```

Start it:

```sh
termdeck start app --layout grid --file deck.termdeck
```

## Commands

```sh
termdeck start [name] [options]
termdeck attach [name]
termdeck layout [name] <grid|h2|v2|single|main>
termdeck summary [--target target] <text>
termdeck list [name]
termdeck kill <name>
termdeck doctor
```

Useful examples:

```sh
# Attach to an existing deck
termdeck attach app

# Change an existing deck to top/bottom split
termdeck layout app v2

# Update the current pane summary from inside a pane
termdeck summary 'debugging websocket reconnects'

# Update a pane summary from outside tmux
termdeck summary --target app:0.1 'test watcher'

# List all panes with cwd, summary, and active command
termdeck list
```

## Resizing Panes

`termdeck` enables tmux mouse support, so you can drag pane borders directly in
iTerm2 or Ghostty.

Normal tmux resize bindings also work:

```text
prefix + arrow keys
prefix + : resize-pane -L 10
prefix + : resize-pane -R 10
prefix + : resize-pane -U 5
prefix + : resize-pane -D 5
```

The default tmux prefix is `Ctrl-b`.

## Why tmux?

Terminal emulation is complex and easy to get wrong. `termdeck` keeps the hard
PTY, shell, scrollback, copy mode, mouse, resize, and process isolation behavior
inside tmux, then adds a small task-oriented layer for templates and pane
summaries.

That makes the tool practical to run every day and keeps memory usage low.

## License

MIT

## Development

Run the local smoke test:

```sh
./tests/smoke.sh
```

The test uses an isolated tmux server, so it does not touch your normal tmux
sessions.
