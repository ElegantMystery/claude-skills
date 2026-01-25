---
name: Fetch Todos on Startup
description: Fetches todo tasks from a Notion kanban board and adds them to Claude Code's built-in todo list. Triggered automatically when Claude Code starts.
version: 0.1.0
trigger: startup
---

# Fetch Todos on Startup

This skill automatically fetches "Not Started" tasks from a Notion kanban board and populates Claude Code's `/todos` list when a new session begins.

## When to Use

This skill is triggered automatically on Claude Code startup via a hook. It can also be manually invoked with `/fetch-todos-on-startup`.

## Prerequisites

1. **Notion Integration Token**: Set the `NOTION_API_KEY` environment variable with your Notion integration token
2. **Notion Page Access**: The integration must have access to the page containing your kanban board
3. **Page Naming Convention**: The Notion page name must match the current project directory name

## Core Workflow

### Step 1: Get Project Name

Determine the current project name from the working directory:

```bash
basename "$(pwd)"
```

This project name will be used to find the matching Notion page.

### Step 2: Search for Notion Page

Use the Notion API to search for a page matching the project name:

```bash
curl -s -X POST 'https://api.notion.com/v1/search' \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{
    "query": "<project_name>",
    "filter": {
      "property": "object",
      "value": "page"
    }
  }'
```

### Step 3: Find the Kanban Database

Once you have the page, find the kanban board database within it. Look for a database block that's a child of the page:

```bash
curl -s "https://api.notion.com/v1/blocks/<page_id>/children" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28"
```

Look for blocks with `"type": "child_database"` to find the kanban board.

### Step 4: Query "Not Started" Tasks

Query the database for tasks with status "Not Started" (or equivalent like "To Do", "Backlog"):

```bash
curl -s -X POST "https://api.notion.com/v1/databases/<database_id>/query" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{
    "filter": {
      "property": "Status",
      "status": {
        "equals": "Not started"
      }
    }
  }'
```

**Note**: The status property name and values may vary. Common variations:
- Property names: "Status", "State", "Stage"
- Not started values: "Not started", "To Do", "Backlog", "Todo", "New"

### Step 5: Add Tasks to Claude Code's Todo List

For each task retrieved from Notion, use the `TaskCreate` tool to add it to Claude Code's built-in todo list:

```
TaskCreate:
  subject: <task title from Notion>
  description: <task description/content from Notion>
  activeForm: <present continuous form, e.g., "Implementing feature X">
```

## Guidelines

1. **Handle Missing Environment Variable**: If `NOTION_API_KEY` is not set, inform the user and provide setup instructions
2. **Handle Page Not Found**: If no Notion page matches the project name, notify the user
3. **Handle Empty Tasks**: If no "Not Started" tasks exist, inform the user that the kanban is clear
4. **Preserve Task Details**: Extract as much context as possible from Notion tasks (title, description, properties)
5. **Avoid Duplicates**: Check existing todos before adding to prevent duplicates

## Status Mapping

Common Notion kanban status values to look for "Not Started" tasks:

| Notion Status | Should Fetch |
|---------------|--------------|
| Not started   | Yes          |
| To Do         | Yes          |
| Backlog       | Yes          |
| Todo          | Yes          |
| New           | Yes          |
| In Progress   | No           |
| Done          | No           |
| Completed     | No           |

## Error Handling

- **401 Unauthorized**: Invalid or expired Notion API key
- **404 Not Found**: Page or database not found, or integration lacks access
- **400 Bad Request**: Invalid filter property - check the database schema

## Example Output

```
Fetched 3 tasks from Notion project "my-awesome-app":

1. [Created] Implement user authentication
2. [Created] Add unit tests for API endpoints
3. [Created] Update README documentation

Tasks added to /todos. Use `/todos` to view your task list.
```

## Setup Instructions

### 1. Create a Notion Integration

1. Go to https://www.notion.so/my-integrations
2. Click "New integration"
3. Name it (e.g., "Claude Code Sync")
4. Select the workspace
5. Copy the "Internal Integration Token"

### 2. Set Environment Variable

Add to your shell profile (`~/.bashrc`, `~/.zshrc`, etc.):

```bash
export NOTION_API_KEY="your_integration_token_here"
```

### 3. Grant Page Access

1. Open your project's Notion page (with the kanban board)
2. Click "..." menu → "Add connections"
3. Select your integration

### 4. Configure Startup Hook

Add to your Claude Code settings (`.claude/settings.local.json` or global settings):

```json
{
  "hooks": {
    "PostSessionStart": [
      {
        "type": "skill",
        "skill": "fetch-todos-on-startup"
      }
    ]
  }
}
```

Or configure via Claude Code CLI:

```bash
claude config set hooks.PostSessionStart '[{"type": "skill", "skill": "fetch-todos-on-startup"}]'
```
