#!/bin/bash

# 1. Ensure we are in the project root
# This matches the "cd /path-to-your-project" part of your cron command.
# $(dirname "$0") gets the 'scripts' folder, and /.. goes to the root.
cd "$(dirname "$0")/.." || exit 1

# Prevent multiple instances if the script is run multiple times
pkill -f "flarum-scheduler-loop" || true

echo "⏰ Starting Flarum Scheduler (simulated cron)..."

# Run the loop in the background
(
  exec -a flarum-scheduler-loop bash -c '
    while true; do
      # 2. Check if Flarum is actually installed before trying to run
      if [ -f "flarum" ]; then

          # 3. Run the scheduler
          php flarum schedule:run >> /dev/null 2>&1
          
      fi
      
      # 4. Wait 60 seconds before next run
      # You can adjust this if necessary,
      # but running it at higher speeds in a cloud development environment
      # may have unintended consequences.
      sleep 60
    done
  '
) &

echo "✅ Scheduler running in background."
