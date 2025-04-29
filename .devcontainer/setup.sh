#!/bin/bash
set -e

# Make bin/dev executable
chmod +x /workspace/bin/dev

# Update gems and install dependencies
cd /workspace
bundle install

# Prepare database
bundle exec rails db:prepare

echo "Setup complete! Run 'bin/dev' to start the Rails server." 