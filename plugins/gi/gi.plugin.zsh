# gi - Local gitignore template manager
# Generates .gitignore files from local templates

# Set gitignore templates repository path
# Resolve to the actual plugin directory (follow symlink if needed)
GI_TEMPLATES_DIR="${0:A:h}/gitignore"

# Helper function to find template file
_gi_find_template() {
    local template="$1"
    local template_file=""

    # Search in main directory
    template_file=$(find "$GI_TEMPLATES_DIR" -maxdepth 1 -name "*.gitignore" -iname "${template}.gitignore" 2>/dev/null | head -1)

    # Search in Global directory
    if [[ -z "$template_file" ]]; then
        template_file=$(find "$GI_TEMPLATES_DIR/Global" -maxdepth 1 -name "*.gitignore" -iname "${template}.gitignore" 2>/dev/null | head -1)
    fi

    # Search in community directory
    if [[ -z "$template_file" ]]; then
        template_file=$(find "$GI_TEMPLATES_DIR/community" -name "*.gitignore" -iname "${template}.gitignore" 2>/dev/null | head -1)
    fi

    echo "$template_file"
}

# Main function
gi() {
    # Show help
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        echo "Usage: gi [-f|--force] <template...> [dest]"
        echo "       gi list [-a|--all]"
        echo ""
        echo "Commands:"
        echo "  gi <template...> [dest]  - Merge .gitignore templates to dest (default: current dir)"
        echo "  gi list                  - List available templates (root directory only)"
        echo "  gi list -a/--all         - List all templates including Global and community"
        echo "  gi update                - Update gitignore templates (git pull)"
        echo ""
        echo "Options:"
        echo "  -f, --force              - Overwrite existing .gitignore without confirmation"
        echo ""
        echo "Examples:"
        echo "  gi python .                     - Single template to current directory"
        echo "  gi python Autotools .           - Merge multiple templates"
        echo "  gi python Node JetBrains ~/proj - Merge 3 templates to ~/proj"
        echo "  gi -f python .                  - Force overwrite without confirmation"
        echo "  gi list                         - List main templates"
        echo "  gi list -a                      - List all templates"
        return 0
    fi

    # Parse force flag
    local force=0
    if [[ "$1" == "-f" || "$1" == "--force" ]]; then
        force=1
        shift
    fi

    # Update templates
    if [[ "$1" == "update" ]]; then
        if [[ -d "$GI_TEMPLATES_DIR" ]]; then
            echo "Updating gitignore templates..."
            (cd "$GI_TEMPLATES_DIR" && git pull origin main)
            echo "Done!"
        else
            echo "Error: Templates directory not found at $GI_TEMPLATES_DIR" >&2
            return 1
        fi
        return 0
    fi

    # List available templates
    if [[ "$1" == "list" || "$1" == "-l" || "$1" == "--list" ]]; then
        if [[ ! -d "$GI_TEMPLATES_DIR" ]]; then
            echo "Error: Templates directory not found at $GI_TEMPLATES_DIR" >&2
            echo "Please run 'git submodule update --init --recursive' in the plugin directory" >&2
            return 1
        fi

        if [[ "$2" == "-a" || "$2" == "--all" ]]; then
            echo "=== Main Templates ==="
            ls "$GI_TEMPLATES_DIR"/*.gitignore 2>/dev/null | xargs -I {} basename {} .gitignore | sort
            echo ""
            echo "=== Global Templates ==="
            ls "$GI_TEMPLATES_DIR/Global"/*.gitignore 2>/dev/null | xargs -I {} basename {} .gitignore | sort
            echo ""
            echo "=== Community Templates ==="
            find "$GI_TEMPLATES_DIR/community" -name "*.gitignore" 2>/dev/null | xargs -I {} basename {} .gitignore | sort -u
        else
            ls "$GI_TEMPLATES_DIR"/*.gitignore 2>/dev/null | xargs -I {} basename {} .gitignore | sort
        fi
        return 0
    fi

    # Check templates directory exists
    if [[ ! -d "$GI_TEMPLATES_DIR" ]]; then
        echo "Error: Templates directory not found at $GI_TEMPLATES_DIR" >&2
        echo "Please run 'git submodule update --init --recursive' in the plugin directory" >&2
        return 1
    fi

    # Parse arguments
    # Last arg is dest if it's an existing directory, otherwise use "."
    local -a templates=()
    local dest="."
    local last_arg="${@[-1]}"

    if [[ -d "$last_arg" ]]; then
        dest="$last_arg"
        templates=("${@:1:-1}")
    else
        dest="."
        templates=("$@")
    fi

    if [[ ${#templates[@]} -eq 0 ]]; then
        echo "Error: Template name required" >&2
        echo "Run 'gi list' to see available templates" >&2
        return 1
    fi

    # Find all template files
    local -a template_files=()
    local -a found_names=()
    local t file

    for t in "${templates[@]}"; do
        file=$(_gi_find_template "$t")
        if [[ -n "$file" ]]; then
            template_files+=("$file")
            found_names+=("$(basename "$file")")
        else
            echo "Error: Template '${t}' not found" >&2
            echo "Run 'gi list' to see available templates" >&2
            return 1
        fi
    done

    # Merge templates into .gitignore
    local output_file="$dest/.gitignore"

    # Check if file exists and ask for confirmation
    if [[ -f "$output_file" && $force -eq 0 ]]; then
        echo "Warning: $output_file already exists."
        read "confirm?Overwrite? [y/N]: "
        if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
            echo "Aborted."
            return 1
        fi
    fi

    # Write header and merge content
    {
        echo "# Generated by gi - $(date '+%Y-%m-%d %H:%M:%S')"
        echo "# Templates: ${found_names[*]}"
        echo ""

        for file in "${template_files[@]}"; do
            echo "# === $(basename "$file") ==="
            cat "$file"
            echo ""
        done
    } > "$output_file"

    if [[ ${#templates[@]} -eq 1 ]]; then
        echo "Created $output_file from ${found_names[1]}"
    else
        echo "Created $output_file from ${#templates[@]} templates: ${found_names[*]}"
    fi
}