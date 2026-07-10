# modular-shell-prompt

A modular bash prompt built around a `PROMPT_COMMAND` hook. It renders an optional SSH host tag, the current git branch, and the exit status of the previous command. Segments live in `lib/` and are enabled from a small TOML file.

## Quick start

```sh
git clone https://github.com/omk540/modular-shell-prompt
cd modular-shell-prompt
./install.sh --dry-run
./install.sh
exec bash
```

`install.sh` copies the prompt to `${XDG_CONFIG_HOME:-$HOME/.config}/modular-prompt` and appends a marked source line to `~/.bashrc`. Running it again does not add a second line.

## Flags

| Flag | Default | Effect |
| --- | --- | --- |
| `--dry-run` | off | Print the copy and append steps without touching files. |
| `--bashrc PATH` | `$HOME/.bashrc` | Startup file to update. |
| `-h`, `--help` | off | Print usage and exit 0. |

## Environment and config

| Name | Default | Effect |
| --- | --- | --- |
| `PROMPT_CONFIG` | repo `config/prompt.toml` | Alternate TOML settings file. |
| `PROMPT_SHOW_GIT` | from config | Override git segment with `true` or `false`. |
| `PROMPT_SHOW_EXIT` | from config | Override exit segment with `true` or `false`. |
| `PROMPT_SHOW_SSH` | from config | Override SSH host segment with `true` or `false`. |
| `PROMPT_COLOR` | from config | `auto` or `never`. |

Config keys are `show_git`, `show_exit`, `show_ssh`, `color`, and `separator`.

```toml
show_git = true
show_exit = true
show_ssh = false
color = "auto"
separator = " "
```

## Sample output

```text
ada@host:~/src/project (main) [0] $
ada@host:~/src/project (feature/prompt*) [130] $
```

The `*` marks a dirty git worktree. A non-zero exit status is colored red by the prompt.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Install completed or help shown. |
| `1` | Unknown option or missing `--bashrc` value. |
| other | A copy or write step failed. |

## Tests

```sh
bash -n prompt.sh install.sh lib/*.sh
shellcheck -S error prompt.sh install.sh lib/*.sh
python3 -c 'import pathlib,tomllib; tomllib.loads(pathlib.Path("config/prompt.toml").read_text())'
```

The prompt avoids network calls and third-party packages. It is intended for bash; the segment files are sourced, not executed.
