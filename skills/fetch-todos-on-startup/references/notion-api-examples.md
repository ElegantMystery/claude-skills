# Notion API Response Examples

This document provides example responses from the Notion API to help parse task data.

## Search Response Example

When searching for a page by project name:

```json
{
  "object": "list",
  "results": [
    {
      "object": "page",
      "id": "abc123-def456-789",
      "created_time": "2024-01-15T10:00:00.000Z",
      "last_edited_time": "2024-01-20T15:30:00.000Z",
      "parent": {
        "type": "workspace",
        "workspace": true
      },
      "properties": {
        "title": {
          "id": "title",
          "type": "title",
          "title": [
            {
              "type": "text",
              "text": {
                "content": "my-project-name"
              },
              "plain_text": "my-project-name"
            }
          ]
        }
      },
      "url": "https://www.notion.so/my-project-name-abc123def456789"
    }
  ],
  "has_more": false
}
```

## Block Children Response (Finding Database)

When fetching child blocks to find the kanban database:

```json
{
  "object": "list",
  "results": [
    {
      "object": "block",
      "id": "block-id-1",
      "type": "heading_1",
      "heading_1": {
        "rich_text": [{"plain_text": "Project Overview"}]
      }
    },
    {
      "object": "block",
      "id": "kanban-db-id-xyz",
      "type": "child_database",
      "child_database": {
        "title": "Tasks"
      }
    }
  ],
  "has_more": false
}
```

The `child_database` block contains your kanban board. Use its `id` for querying tasks.

## Database Query Response (Tasks)

When querying the database for "Not started" tasks:

```json
{
  "object": "list",
  "results": [
    {
      "object": "page",
      "id": "task-id-1",
      "properties": {
        "Name": {
          "id": "title",
          "type": "title",
          "title": [
            {
              "type": "text",
              "text": {"content": "Implement user authentication"},
              "plain_text": "Implement user authentication"
            }
          ]
        },
        "Status": {
          "id": "status-prop-id",
          "type": "status",
          "status": {
            "id": "status-not-started",
            "name": "Not started",
            "color": "default"
          }
        },
        "Priority": {
          "id": "priority-prop-id",
          "type": "select",
          "select": {
            "name": "High",
            "color": "red"
          }
        },
        "Description": {
          "id": "desc-prop-id",
          "type": "rich_text",
          "rich_text": [
            {
              "type": "text",
              "text": {"content": "Add JWT-based authentication for API endpoints"},
              "plain_text": "Add JWT-based authentication for API endpoints"
            }
          ]
        }
      }
    },
    {
      "object": "page",
      "id": "task-id-2",
      "properties": {
        "Name": {
          "id": "title",
          "type": "title",
          "title": [
            {
              "type": "text",
              "text": {"content": "Write unit tests"},
              "plain_text": "Write unit tests"
            }
          ]
        },
        "Status": {
          "id": "status-prop-id",
          "type": "status",
          "status": {
            "id": "status-not-started",
            "name": "Not started",
            "color": "default"
          }
        }
      }
    }
  ],
  "has_more": false
}
```

## Extracting Task Information

### Getting the Task Title

Navigate: `result.properties.Name.title[0].plain_text`

Or for other title property names, look for `type: "title"` in properties.

### Getting the Description

Common property names: "Description", "Notes", "Details"

Navigate: `result.properties.Description.rich_text[0].plain_text`

### Getting Priority

Navigate: `result.properties.Priority.select.name`

## Database Schema Discovery

To discover the schema of a database (property names and types):

```bash
curl -s "https://api.notion.com/v1/databases/<database_id>" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28"
```

Response includes all properties and their configurations:

```json
{
  "object": "database",
  "id": "database-id",
  "title": [{"plain_text": "Tasks"}],
  "properties": {
    "Name": {
      "id": "title",
      "type": "title",
      "title": {}
    },
    "Status": {
      "id": "abc",
      "type": "status",
      "status": {
        "options": [
          {"id": "1", "name": "Not started", "color": "default"},
          {"id": "2", "name": "In progress", "color": "blue"},
          {"id": "3", "name": "Done", "color": "green"}
        ],
        "groups": [
          {"id": "g1", "name": "To-do", "option_ids": ["1"]},
          {"id": "g2", "name": "In progress", "option_ids": ["2"]},
          {"id": "g3", "name": "Complete", "option_ids": ["3"]}
        ]
      }
    }
  }
}
```

Use this to find the exact property name for status and its "not started" value.
