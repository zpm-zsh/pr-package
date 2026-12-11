# Plugin for ZSH who display package.json info

Plugin creates a global variable `pr_package` with `name@version` of the nearest `package.json` (current or a parent directory). Only top-level `name` and `version` keys are read, with zsh regex and no forks. The result is cached by file path and modification time. The segment is hidden when there is no `package.json` or it has no `version`; without `name` only the version is shown.

### Example

```sh
PROMPT='$pr_package ...REST OF PROMPT'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_PACKAGE_SYMBOL` | `󰏗` | Symbol before the package (Nerd Font `nf-md-package_variant_closed`, U+F03D7) |

## Installation

Depends on [zsh-colors](https://github.com/zpm-zsh/colors); zpm loads it automatically.

* Add `zpm load zpm-zsh/pr-package` into your `.zshrc`
