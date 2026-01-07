#!/bin/bash

# This script should be run AFTER the Flarum web installer is successfully completed.
# This script will:
#   1. Fix incorrect base url issue caused by Firebase Studio
#   2. Change debug to true for easier debugging
#   3. Install some useful extension (e.g. Extension Manager)

# --- DEFAULTS ---
CONFIG_FILE="config.php"
INSTALL_EXT_MANAGER=true
INSTALL_CLI=true
DEV_DIR="dev"

# Exit on error
set -e              # Exit immediately if a command exits with a non-zero status
set -o pipefail     # Exit if any command in a pipe fails

# Function to handle errors
error_handler() {
    echo ""
    echo "❌ An error occurred on line $1"
    echo "❌ Post-install aborted."
    exit 1
}
trap 'error_handler $LINENO' ERR

# --- HELP FUNCTION ---
show_help() {
    echo "Usage: ./scripts/post-install.sh [OPTIONS]"
    echo ""
    echo "Description:"
    echo "  Fixes Flarum config for IDX, enables debug, and installs tools."
    echo ""
    echo "Options:"
    echo "  -c, --config <file>   Path to the Flarum config file."
    echo "                        Default: $CONFIG_FILE"
    echo "  -d, --dev-dir <name>  Name of the local extension development folder."
    echo "                        Default: $DEV_DIR"
    echo "  --skip-ext            Skip installing the Flarum Extension Manager."
    echo "  --skip-cli            Skip installing Flarum CLI tools (fl1/fl2)."
    echo "  -h, --help            Show this help message and exit."
    echo ""
    exit 0
}

# --- ARGUMENT PARSING ---
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -c|--config) CONFIG_FILE="$2"; shift ;;
        -d|--dev-dir) DEV_DIR="$2"; shift ;;
        --skip-ext) INSTALL_EXT_MANAGER=false ;;
        --skip-cli) INSTALL_CLI=false ;;
        -h|--help) show_help ;;
        *) echo "❌ Unknown parameter: $1"; show_help ;;
    esac
    shift
done

if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Error: Flarum configuration file ($CONFIG_FILE) not found."
    echo "Please ensure you have completed the web installation first."
    exit 1
fi

echo "⚙️  Starting post-install configuration adjustments for Flarum..."

# 1. Fix the 'url' setting: change http to https
echo "   - Changing protocol from http to https..."
sed -i 's|http://|https://|g' "$CONFIG_FILE"

# 2. Fix the 'url' setting: remove the internal port (e.g., :9002)
echo "   - Removing internal port number from the URL..."
sed -i 's|:[0-9]\+'\''|'\''|g' "$CONFIG_FILE"

# 3. Change 'debug' setting from false to true
echo "   - Setting debug mode to true..."
sed -i "s|'debug' => false|'debug' => true|g" "$CONFIG_FILE"

# 4. Configure Composer for local development
echo "   - Configuring Composer for local extension development in '$DEV_DIR'..."
mkdir -p "$DEV_DIR"

# This adds the path repository to composer.json
composer config repositories.local path "$DEV_DIR/*"

echo "✅ Configuration adjustments complete."
echo ""

# 5. Install Extension Manager
if [ "$INSTALL_EXT_MANAGER" = true ]; then
    echo "📦 Installing Useful Extension for Flarum..."
    composer require flarum/extension-manager:"*"
else
    echo "⏭️  Skipping Extension Manager installation."
fi

# 6. Install CLI
if [ "$INSTALL_CLI" = true ]; then
    echo "💻 Installing Flarum CLI v2 and v3..."
    npm install -g fl1@npm:@flarum/cli@2 --force # For Flarum CLI v2 (compatible with Flarum v1)
    npm install -g fl2@npm:@flarum/cli@3 --force # For Flarum CLI v3 (compatible with Flarum v2)
    echo "⌨️ Use 'fl1' for Flarum CLI v2 (compatible with Flarum v1)"
    echo "⌨️ Use 'fl2' for Flarum CLI v3 (compatible with Flarum v2)"
else
    echo "⏭️  Skipping Flarum CLI installation."
fi

echo "🎉 Post-install script finished. You can now refresh your Flarum preview."
echo "For better view, you may want to open the preview in a new tab."