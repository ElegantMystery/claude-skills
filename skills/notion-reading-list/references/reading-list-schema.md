# Reading List — Verified Schema & API Payload Reference

The actual target database, discovered via the Notion API:

- **Name**: `Reading list`
- **ID**: `17eebde6-d809-814a-939e-da5caef5014d`

## Properties (verified)

| Property     | Type           | Values / Notes                                                     |
|--------------|----------------|--------------------------------------------------------------------|
| `Name`       | title          | Book title (required — the row's title)                            |
| `Author`     | rich_text      | Author name                                                        |
| `Status`     | status         | `Not started`, `In progress`, `Done`                               |
| `Score`      | select         | `⭐️`, `⭐️⭐️`, `⭐️⭐️⭐️`, `⭐️⭐️⭐️⭐️`, `⭐️⭐️⭐️⭐️⭐️`, `TBD` |
| `Type`       | multi_select   | Genre — see options below                                         |
| `Link`       | url            | Link to the book                                                  |
| `Completed`  | date (range)   | `start` = date started reading, `end` = date finished            |

No dedicated Notes property exists — long notes go in the page body (bottom of this
file). `Score` is a **select of star-emoji strings**, not a number.

### `Type` (genre) options

| Option    | English meaning     |
|-----------|---------------------|
| `小说`    | Fiction / novel     |
| `扑克`    | Poker               |
| `个人提升`| Self-improvement    |
| `文学`    | Literature          |
| `历史`    | History             |
| `经济学`  | Economics           |
| `社会学`  | Sociology           |
| `计算机`  | Computer science    |
| `技能`    | Skills              |
| `心理学`  | Psychology          |
| `哲学`    | Philosophy          |

Notion rejects unknown select/multi_select options. Map user input to one of these,
or add the option in the Notion UI first.

## Reading a Property (query response → value)

| Property    | Path to plain value                          |
|-------------|----------------------------------------------|
| `Name`      | `properties.Name.title[0].plain_text`        |
| `Author`    | `properties.Author.rich_text[0].plain_text`  |
| `Status`    | `properties.Status.status.name`              |
| `Score`     | `properties.Score.select.name`               |
| `Type`      | `properties.Type.multi_select[].name` (array)|
| `Link`      | `properties.Link.url`                        |
| `Completed` | `properties.Completed.date.start`            |

Guard for empty arrays / nulls — unset title/rich_text yields `[]`, unset
select/status/date/url yields `null`.

## Writing a Property (payload shapes)

Use inside the `properties` object of `POST /v1/pages` (create) or
`PATCH /v1/pages/<id>` (update):

```jsonc
{
  "Name":      { "title": [{ "text": { "content": "Dune" } }] },
  "Author":    { "rich_text": [{ "text": { "content": "Frank Herbert" } }] },
  "Status":    { "status": { "name": "In progress" } },   // Not started | In progress | Done
  "Score":     { "select": { "name": "⭐️⭐️⭐️⭐️⭐️" } },   // one of the emoji strings, or "TBD"
  "Type":      { "multi_select": [{ "name": "小说" }, { "name": "文学" }] },
  "Link":      { "url": "https://example.com/dune" },

  // Completed as a RANGE — started only:
  "Completed": { "date": { "start": "2026-07-29" } },
  // Completed with a finish date (keep the original start!):
  "Completed": { "date": { "start": "2026-07-01", "end": "2026-07-29" } }
}
```

Notes:
- **Completed is a range.** On "start reading", send `start` only. On "finish", send
  both `start` (the original start, read back from the row first) and `end` (today).
  Notion rejects an `end` without a `start`.
- Convert a spoken score to the emoji string: "5 stars" → `⭐️⭐️⭐️⭐️⭐️`,
  "3 stars" → `⭐️⭐️⭐️`, "not rated yet" → `TBD`.
- To clear a value: `"Author": { "rich_text": [] }`, `"Score": { "select": null }`,
  `"Completed": { "date": null }`, `"Type": { "multi_select": [] }`.

## Common Filters (query body)

```jsonc
// Currently reading
{ "filter": { "property": "Status", "status": { "equals": "In progress" } } }

// Want to read
{ "filter": { "property": "Status", "status": { "equals": "Not started" } } }

// Finished, highest-rated first
{
  "filter": { "property": "Status", "status": { "equals": "Done" } },
  "sorts":  [{ "property": "Completed", "direction": "descending" }]
}

// Title search
{ "filter": { "property": "Name", "title": { "contains": "1984" } } }

// By genre
{ "filter": { "property": "Type", "multi_select": { "contains": "计算机" } } }

// By author
{ "filter": { "property": "Author", "rich_text": { "contains": "东野圭吾" } } }
```

## Adding Long Notes as Page Body

There is no Notes property, so append paragraph blocks to the book's page:

```bash
curl -s -X PATCH "https://api.notion.com/v1/blocks/<page_id>/children" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{
    "children": [
      { "object": "block", "type": "paragraph",
        "paragraph": { "rich_text": [{ "type": "text",
          "text": { "content": "Great twist ending." } }] } }
    ]
  }'
```

## Real Row Examples (from the live database)

```
Name='毕业'                | Author='东野圭吾' | Status=In progress | Score=None | Type=[]
Name='斯泰尔斯庄园奇案'   | Author='阿加莎'   | Status=Done        | Score=None | Type=[]
Name='1984'               | Author=''         | Status=Done        | Score=None | Type=[]
```

Note existing rows may leave `Author`, `Score`, and `Type` empty — don't assume every
field is populated when reading.
