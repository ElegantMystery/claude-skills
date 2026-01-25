#!/bin/bash
# fetch-notion-todos.sh
# Helper script for the fetch-todos-on-startup skill
# This script checks prerequisites and outputs instructions for Claude

set -e

# Check if NOTION_API_KEY is set
if [ -z "$NOTION_API_KEY" ]; then
    echo "<startup-hook-result>"
    echo "NOTION_API_KEY environment variable is not set."
    echo "Please set NOTION_API_KEY to use the fetch-todos-on-startup skill."
    echo "See: https://www.notion.so/my-integrations"
    echo "</startup-hook-result>"
    exit 0
fi

# Get project name from current directory
PROJECT_NAME=$(basename "$(pwd)")

echo "<startup-hook-result>"
echo "Ready to fetch todos from Notion."
echo "Project name: $PROJECT_NAME"
echo "Please run the fetch-todos-on-startup skill to sync 'Not started' tasks from the Notion kanban board."
echo "</startup-hook-result>"
