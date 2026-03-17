# zsh-plugins

A collection of zsh plugins managed in a single repository.

## Plugins

| Plugin | Description |
|--------|-------------|
| [gi](#gi---gitignore-template-manager) | Local gitignore template manager |

---

## gi - Local gitignore template manager

A zsh plugin for quickly generating `.gitignore` files from local templates. Based on [github/gitignore](https://github.com/github/gitignore) repository.

### Installation

#### Using zinit (Recommended)

Add the following to your `.zshrc`:

```zsh
zinit ice atclone'git submodule update --init --recursive' \
           atpull'git submodule update --remote'
zinit light joest67/zsh-plugins
```

**Options:**

| Parameter | Description |
|-----------|-------------|
| `atclone` | Initialize submodules after cloning |
| `atpull` | Update submodules when running `zinit update` |

**With Turbo mode (lazy loading):**

```zsh
zinit ice wait lucid \
           atclone'git submodule update --init --recursive' \
           atpull'git submodule update --remote'
zinit light yourusername/zsh-plugins
```

### Usage

#### Copy single template

```zsh
gi python .                    # Copy Python.gitignore to current directory
gi python /path/to/project     # Copy to specified directory
```

#### Merge multiple templates

```zsh
gi python Autotools .          # Merge Python + Autotools to current directory
gi python Node JetBrains ~/proj  # Merge 3 templates to ~/proj
gi Go Rust macOS ./backend     # Merge Go, Rust, and macOS templates
```

#### Overwrite existing files

If `.gitignore` already exists, you will be prompted for confirmation:

```zsh
gi python .                    # Prompts: "Overwrite? [y/N]: "
```

Use `-f` or `--force` to skip confirmation (useful for scripts):

```zsh
gi -f python .                 # Force overwrite without confirmation
gi --force python Node .       # Force overwrite with multiple templates
```

#### List available templates

```zsh
gi list          # List main templates only
gi list -a       # List all templates (including Global and community)
gi list --all
```

#### Update templates

```zsh
gi update        # Pull latest templates from upstream
```

#### Show help

```zsh
gi -h
gi --help
```

### Available Templates

The plugin includes templates from:

- **Main templates**: Python, Node, Java, Go, Rust, Swift, etc.
- **Global templates**: JetBrains, VSCode, Emacs, macOS, Linux, Windows, etc.
- **Community templates**: Various frameworks, tools, and language-specific templates

---

## Adding New Plugins

To add a new plugin to this repository:

1. Create a new directory under `plugins/`:

```zsh
mkdir plugins/your-plugin
```

2. Create your plugin file:

```zsh
touch plugins/your-plugin/your-plugin.plugin.zsh
```

3. Register the plugin in `zsh-plugins.plugin.zsh`:

```zsh
# Add this line in zsh-plugins.plugin.zsh
[[ -f "$_plugin_dir/your-plugin/your-plugin.plugin.zsh" ]] && source "$_plugin_dir/your-plugin/your-plugin.plugin.zsh"
```

4. Update README.md to document your new plugin.

### With submodules

If your plugin needs a git submodule:

```zsh
cd plugins/your-plugin
git submodule add https://github.com/example/dependency.git
```

---

## Directory Structure

```
zsh-plugins/
├── README.md
├── zsh-plugins.plugin.zsh    # Main entry point (loads all plugins)
└── plugins/
    ├── gi/
    │   ├── gi.plugin.zsh
    │   └── gitignore/        # Submodule: github/gitignore
    └── your-plugin/          # Add more plugins here
        └── your-plugin.plugin.zsh
```

## License

MIT License
