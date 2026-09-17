# editor-defaults

Editor defaults for mixed-language repositories. The configuration lives in `.editorconfig`; the bundled pre-commit hook enforces the whitespace rules that editors cannot always guarantee.

## Quick start

Install the configuration and hook into an existing checkout:

```sh
./install.sh /path/to/repo
```

Expected output:

```text
installed /path/to/repo/.editorconfig
installed /path/to/repo/.git/hooks/pre-commit
```

A clean commit passes silently. A violation prints the file and reason, then exits non-zero.

## How it works

`.editorconfig` is the source of truth. It sets UTF-8, LF endings, a final newline, and two-space indentation by default. Language sections override the defaults: Python uses four spaces, Go uses tabs, Makefile recipes use tabs, and Markdown permits trailing spaces for hard line breaks.

`hooks/pre-commit` reads the staged index rather than the working tree, so partial staging is respected. It checks for CRLF, missing final newlines, trailing whitespace outside Markdown, and obvious indentation conflicts in Python, Go, and Makefile files.

## Installer options

```text
usage: install.sh [--force] [target-repo]
```

| Option | Meaning |
| --- | --- |
| `--force` | Replace an existing `.editorconfig` in the target repository. |
| `target-repo` | Git checkout to receive the configuration and hook. Defaults to the current directory. |

The installer does not download anything. It copies the two local files and marks the hook executable.

## Project layout

```text
.editorconfig        shared editor rules
install.sh           copies the config and hook into a checkout
hooks/pre-commit     staged-file whitespace checker
tests/run.sh         hook regression tests
```

## Development and tests

Run the regression suite from the repository root:

```sh
./tests/run.sh
```

The suite creates temporary Git repositories, stages files with known whitespace problems, and asserts that the hook accepts or rejects each case.

## Limitations

The hook is a fast guard, not a full formatter. It does not parse every language grammar and does not replace `gofmt`, `black`, or project-specific linters. Markdown trailing spaces are intentionally allowed because they encode hard line breaks.

## License

MIT. See `LICENSE`.
