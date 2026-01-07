#!/bin/bash

# --- DEFAULTS ---
DB_NAME="flarum"

# Exit on error
set -e              # Exit immediately if a command exits with a non-zero status
set -o pipefail     # Exit if any command in a pipe fails

# Function to handle errors
error_handler() {
    echo ""
    echo "❌ An error occurred on line $1"
    echo "❌ Uninstall aborted."
    exit 1
}
# Trap errors and call the handler
trap 'error_handler $LINENO' ERR

# --- HELP FUNCTION ---
show_help() {
    echo "Usage: ./scripts/reinstall.sh [OPTIONS]"
    echo ""
    echo "Description:"
    echo "  Removes Flarum installation and drops the database."
    echo ""
    echo "Options:"
    echo "  -d, --db <name>       MySQL database name to drop."
    echo "                        Default: $DB_NAME"
    echo "  -h, --help            Show this help message and exit."
    echo ""
    exit 0
}

# --- ARGUMENT PARSING ---
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -d|--db) DB_NAME="$2"; shift ;;
        -h|--help) show_help ;;
        *) echo "❌ Unknown parameter: $1"; show_help ;;
    esac
    shift
done

# WARNING: This script deletes all Flarum data!

echo "⚠️  WARNING: This will delete your Flarum installation and DROP the database '$DB_NAME'."
echo "This action cannot be undone."
read -p "Type 'yes' to confirm: " confirmation

if [[ "$confirmation" != "yes" && "$confirmation" != "YES" ]]; then
    echo "Aborted."
    exit 1
fi

echo "🗑️  Dropping Database '$DB_NAME'..."
mysql -u root -e "DROP DATABASE IF EXISTS $DB_NAME;"

echo "🗑️  Cleaning files..."
# Remove Flarum files but keep our scripts and config
rm -rf public storage vendor temp-vendor composer.json composer.lock flarum LICENSE CHANGELOG.md site.php extend.php config.php .editorconfig .nginx.conf 

echo "✨ Clean up complete."