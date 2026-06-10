# tmux-layout-vault

A small versioned layout store for tmux sessions. Layout files are JSON-compatible YAML, so the bootstrap script can validate them with the Python standard library and still keep the repository free of package dependencies.

## Why this exists

- Keep session shapes in version control instead of shell history.
- Start repeatable layouts with one command.
- Treat layout files as data: reviewable, diffable, testable.

## Behaviour

- `bin/tmux-up --layout base` starts or reports the `base` session.
- `--dry-run` prints the tmux commands without contacting a server.
- `--list` reads `layouts/*.yaml` and sorts names.
- Layout names are limited to lowercase letters, digits, `_`, and `-`.
- Each layout must declare `version: 1`, a session name, and at least one window.
- Existing sessions are not modified; the script prints the attach command instead.

## Usage

```sh
bin/tmux-up --list
bin/tmux-up --layout eval --dry-run
bin/tmux-up --layout base --session work
```

A layout is a JSON object (also valid YAML):

```json
{"version": 1, "session": "base", "windows": [{"name": "shell", "command": "exec ${SHELL:-/bin/sh}"}]}
```

## Caveats

- The parser is intentionally strict; extra window fields are ignored.
- Commands run inside the user's shell and inherit the environment.
- `--dry-run` needs `python3` but does not need `tmux`.

## Tests

```sh
tests/check_layouts.sh
```
