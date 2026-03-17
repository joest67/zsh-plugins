# gi - Local gitignore template manager
# Generates .gitignore files from local templates

# Set gitignore templates repository path
# Resolve to the actual plugin directory (follow symlink if needed)
GI_TEMPLATES_DIR="${0:A:h}/gitignore"

# Function to copy gitignore template to destination
gi() {
    # Show help
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        echo "Usage: gi <template> [dest]"
        echo "       gi list [-a|--all]"
        echo ""
        echo "Commands:"
        echo "  gi <template> [dest]  - Copy .gitignore template to dest directory (default: current dir)"
        echo "  gi list               - List available templates (root directory only)"
        echo "  gi list -a/--all      - List all templates including Global and community"
        echo "  gi update             - Update gitignore templates (git pull)"
        echo ""
        echo "Examples:"
        echo "  gi python .           - Copy Python.gitignore to current directory"
        echo "  gi python /path/to/project  - Copy Python.gitignore to specified directory"
        echo "  gi list              - List main templates"
        echo "  gi list -a           - List all templates"
        return 0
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

    # Copy template
    local template="$1"
    local dest="${2:-.}"

    if [[ -z "$template" ]]; then
        echo "Error: Template name required" >&2
        echo "Run 'gi list' to see available templates" >&2
        return 1
    fi

    # Validate destination directory
    if [[ ! -d "$dest" ]]; then
        echo "Error: Destination directory '$dest' does not exist" >&2
        return 1
    fi

    # Find template file (case insensitive)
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

    if [[ -z "$template_file" ]]; then
        echo "Error: Template '${template}' not found" >&2
        echo "Run 'gi list' to see available templates" >&2
        return 1
    fi

    # Copy to destination
    cp "$template_file" "$dest/.gitignore"
    echo "Created $dest/.gitignore from $(basename "$template_file")"
}