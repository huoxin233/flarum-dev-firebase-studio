#!/bin/bash

# --- DEFAULTS ---
# Specify version by
# specific version tag (e.g., "v1.8.1", refer to https://packagist.org/packages/flarum/flarum)
# "stable" for latest stable
# "beta" for latest beta
FLARUM_VERSION="stable"
DB_NAME="flarum"
DEST_DIR="."

# Exit on error
set -e              # Exit immediately if a command exits with a non-zero status
set -o pipefail     # Exit if any command in a pipe fails

# Function to handle errors
error_handler() {
    echo ""
    echo "❌ An error occurred on line $1"
    echo "❌ Setup aborted."
    exit 1
}
# Trap errors and call the handler
trap 'error_handler $LINENO' ERR

# --- HELP FUNCTION ---
show_help() {
    echo "Usage: ./scripts/setup.sh [OPTIONS]"
    echo ""
    echo "Description:"
    echo "  Sets up a Flarum environment with MySQL and Composer."
    echo ""
    echo "Options:"
    echo "  -v, --version <ver>   Flarum version to install."
    echo "                        Values: 'stable', 'beta', or specific tag (e.g., 'v1.8.5')."
    echo "                        Default: $FLARUM_VERSION"
    echo "  -d, --db <name>       MySQL database name to create."
    echo "                        Default: $DB_NAME"
    echo "  -p, --path <dir>      Destination directory for installation."
    echo "                        Default: $DEST_DIR"
    echo "  -h, --help            Show this help message and exit."
    echo ""
    exit 0
}

# --- ARGUMENT PARSING ---
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -v|--version) FLARUM_VERSION="$2"; shift ;;
        -d|--db) DB_NAME="$2"; shift ;;
        -p|--path) DEST_DIR="$2"; shift ;;
        -h|--help) show_help ;;
        *) echo "❌ Unknown parameter: $1"; show_help ;;
    esac
    shift
done

echo "🚀 Starting Flarum Environment Setup..."
echo "   - Version: $FLARUM_VERSION"
echo "   - Database: $DB_NAME"
echo "   - Path: $DEST_DIR"

# 1. Wait for MySQL to be ready
echo "⏳ Waiting for MySQL service..."
until mysqladmin ping -h "localhost" --silent; do
    printf "."
    sleep 1
done
echo "✅ MySQL is up!"

# 2. Create the Database
echo "🛠 Checking Database..."
mysql -u root -e "CREATE DATABASE IF NOT EXISTS $DB_NAME;"
echo "✅ Database '$DB_NAME' created."

# 3. Install Flarum if not present
if [ ! -f "$DEST_DIR/public/index.php" ]; then
    echo "📦 Flarum not found. Installing version: $FLARUM_VERSION..."

    if [ "$FLARUM_VERSION" == "stable" ]; then
        composer create-project flarum/flarum:* flarum_temp
    elif [ "$FLARUM_VERSION" == "beta" ]; then
        composer create-project flarum/flarum:* flarum_temp --stability=beta
    else
        composer create-project flarum/flarum flarum_temp "$FLARUM_VERSION" --stability=beta
    fi

    # --- Prevent Overwrites ---
    if [ -f "$DEST_DIR/.gitignore" ]; then
        echo "🗑️  Removing default Flarum .gitignore (preserving repo config)..."
        rm -f flarum_temp/.gitignore
    fi
    if [ -f "$DEST_DIR/README.md" ]; then
        echo "🗑️  Destination README.md detected. Removing Flarum's default README.md to prevent overwrite..."
        rm -f flarum_temp/README.md
    fi
    
    # Move files to root
    echo "🚚 Moving files to $DEST_DIR..."
    mkdir -p "$DEST_DIR"
    shopt -s dotglob
    mv flarum_temp/* "$DEST_DIR"
    rm -rf flarum_temp
    shopt -u dotglob
    
    # Set permissions for storage (critical for Flarum)
    chmod -R 775 "$DEST_DIR/storage"
    chmod -R 775 "$DEST_DIR/public/assets"
    
    echo "✅ Flarum files installed successfully."
else
    echo "ℹ️  Flarum is already installed in $DEST_DIR."
fi

echo "🎉 Setup Complete! You can now access the preview."
echo "⚠️  IMPORTANT FOR INSTALLER:"
echo "------------------------------------------------"
echo "  MySQL Host:      127.0.0.1   <-- DO NOT use localhost"
echo "  MySQL Database:  $DB_NAME"
echo "  MySQL Username:  root"
echo "  MySQL Password:  (may leave empty if you want)"
echo "------------------------------------------------"
echo "❗ Remembber to run Post-Install script after the web installer finished!"