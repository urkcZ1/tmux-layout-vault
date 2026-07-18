# Layout schema

Layout files live in `layouts/<name>.yaml`. Each file is a JSON object with a `.yaml` suffix. JSON is a subset of YAML, so the same file can be inspected with `python3 -m json.tool` and read by the bootstrap script without a YAML package.

## Top level

| field | type | required | notes |
| --- | --- | --- | --- |
| `version` | integer | yes | Must be `1`. |
| `description` | string | no | Short human-readable purpose. |
| `session` | string | yes | Default tmux session name. |
| `windows` | array | yes | At least one window object. |

## Window objects

| field | type | required | notes |
| --- | --- | --- | --- |
| `name` | string | yes | tmux window name. |
| `command` | string | no | Sent to the window after creation. |

## Validation rules

- Layout names are lowercase letters, digits, `_`, and `-`.
- Session names are letters, digits, `_`, `.`, and `-`.
- A missing or empty `windows` array is rejected.
- Unknown fields are ignored by the current parser.

## Example

```json
{
  "version": 1,
  "session": "base",
  "windows": [
    {"name": "shell", "command": "exec ${SHELL:-/bin/sh}"}
  ]
}
```

The `command` string is passed to `tmux send-keys`, so it runs in the user's shell and can use environment variables.
