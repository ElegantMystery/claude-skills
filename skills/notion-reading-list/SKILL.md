---
name: Notion Reading List
description: Read and write the user's "Reading list" table (database) in Notion. Add books, update reading status and star scores, tag by genre, and query the list by status, author, or genre.
version: 0.3.0
---

# Notion Reading List

This skill reads from and writes to the user's **Reading list** database (table) in
Notion. Use it to add books, update reading progress, record a star score, tag by
genre, and query what they're reading or want to read.

The target database has been discovered and its schema baked into this skill:

- **Database name**: `Reading list`
- **Database ID**: `17eebde6-d809-814a-939e-da5caef5014d`

## When to Use

Invoke manually with `/notion-reading-list`, or whenever the user asks to:

- **Read**: "what's on my reading list?", "what am I reading now?", "what have I
  finished?", "show my computer-science books", "find that Agatha Christie book"
- **Start a book** (special workflow): "I'm starting to read <book>", "I just began
  <book>" → creates a row with Author + genre looked up by web search, `Status = In
  progress`, and `Completed.start = today`.
- **Finish a book** (special workflow): "I finished <book>", "done with <book>" →
  sets `Status = Done` and adds `Completed.end = today` (keeping the start date).
- **Other writes**: "add <book> to my reading list", "give <book> 5 stars",
  "tag <book> as 历史"

## Prerequisites

1. **Notion Integration Token**: `NOTION_API_KEY` must be set (already configured in
   this environment).
2. **Database access**: The integration is connected to the `Reading list` database.

All API calls use these headers:

```
Authorization: Bearer $NOTION_API_KEY
Notion-Version: 2022-06-28
Content-Type: application/json
```

Throughout, `DB=17eebde6-d809-814a-939e-da5caef5014d`.

## Schema (verified)

| Property     | Type           | Values / Notes                                                     |
|--------------|----------------|--------------------------------------------------------------------|
| `Name`       | title          | Book title (required)                                               |
| `Author`     | rich_text      | Author name                                                        |
| `Status`     | status         | `Not started`, `In progress`, `Done`                               |
| `Score`      | select         | `⭐️`, `⭐️⭐️`, `⭐️⭐️⭐️`, `⭐️⭐️⭐️⭐️`, `⭐️⭐️⭐️⭐️⭐️`, `TBD` |
| `Type`       | multi_select   | Genre (see list below)                                             |
| `Link`       | url            | Link to the book                                                   |
| `Completed`  | date (range)   | Reading span: `start` = date started, `end` = date finished       |

`Completed` is used as a **date range**: when the user starts a book, set only
`date.start` (the start date); when they finish, keep that `start` and add
`date.end` (the finish date). Today's date is available from the environment.

There is **no** dedicated Notes property — put longer notes in the row's page body
(see references). `Score` is a **select of star emoji**, not a number — send the
matching emoji string, not a digit.

**`Type` (genre) options**: `小说` (fiction), `扑克` (poker), `个人提升`
(self-improvement), `文学` (literature), `历史` (history), `经济学` (economics),
`社会学` (sociology), `计算机` (computer science), `技能` (skills), `心理学`
(psychology), `哲学` (philosophy).

Map an English genre the user says to the closest existing option (e.g.
"computer science" → `计算机`, "history" → `历史`). Notion rejects unknown select
options, so pick from the list above; if none fit, ask the user or add the option in
the Notion UI first.

## Core Workflow

### Read (Query) the List

```bash
curl -s -X POST "https://api.notion.com/v1/databases/$DB/query" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{
    "filter": { "property": "Status", "status": { "equals": "In progress" } },
    "sorts":  [{ "property": "Completed", "direction": "descending" }]
  }'
```

- "Want to read" → `Status = Not started`; "reading now" → `In progress`;
  "finished/read" → `Done`.
- Free-text title search: `{ "property": "Name", "title": { "contains": "1984" } }`.
- Genre: `{ "property": "Type", "multi_select": { "contains": "计算机" } }`.
- Paginate with `start_cursor` while `has_more` is `true`.

Present results as a compact table: **Name — Author — Status — Score** (add Link or
Type when the user asks). Extract values via:
`Name.title[0].plain_text`, `Author.rich_text[0].plain_text`,
`Status.status.name`, `Score.select.name`, `Type.multi_select[].name`,
`Link.url`, `Completed.date.start`. Guard for empty arrays / nulls.

### Trigger — "I'm starting to read <book>"

Add a new row with metadata looked up automatically. Steps:

1. **Look up the book's Author and genre by web search.** Use the WebSearch tool with
   a query like `<book title> book author genre`. Identify the author's name and the
   book's primary genre/subject.
2. **Map the genre to a `Type` option.** Choose the closest existing option (see the
   Schema section) — e.g. sci-fi/novel → `小说`, history → `历史`, programming/tech →
   `计算机`, psychology → `心理学`. If the book is Chinese literature/fiction, prefer
   `小说` or `文学`. If nothing fits, leave `Type` empty rather than inventing an
   option. When unsure between two, you may include both.
3. **Get today's date** from the environment (the current date is provided in
   context; otherwise `date +%F`).
4. **Create the row** — `Status = In progress`, `Completed.start = today`:

```bash
TODAY=$(date +%F)
curl -s -X POST 'https://api.notion.com/v1/pages' \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d "{
    \"parent\": { \"database_id\": \"17eebde6-d809-814a-939e-da5caef5014d\" },
    \"properties\": {
      \"Name\":      { \"title\":     [{ \"text\": { \"content\": \"Dune\" } }] },
      \"Author\":    { \"rich_text\": [{ \"text\": { \"content\": \"Frank Herbert\" } }] },
      \"Type\":      { \"multi_select\": [{ \"name\": \"小说\" }] },
      \"Status\":    { \"status\": { \"name\": \"In progress\" } },
      \"Completed\": { \"date\": { \"start\": \"$TODAY\" } }
    }
  }"
```

Before creating, check the book isn't already a row (query `Name contains <title>`);
if it exists, update that row to `In progress` and set `Completed.start` instead of
adding a duplicate. After creating, report the author and genre you filled in so the
user can correct a bad lookup.

### Trigger — "I finished <book>"

Switch the book to `Done` and record the finish date as the **end** of the
`Completed` range, preserving the original start date.

1. **Find the row** by querying `Name contains <title>`; if several match, ask which.
2. **Read its current `Completed.start`** from the query response (may be null if the
   book was never marked "in progress").
3. **Patch** — set `Status = Done` and `Completed = { start: <original start or
   today>, end: today }`:

```bash
TODAY=$(date +%F)
# START = existing Completed.date.start from step 2, or $TODAY if it was empty
curl -s -X PATCH "https://api.notion.com/v1/pages/<page_id>" \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d "{
    \"properties\": {
      \"Status\":    { \"status\": { \"name\": \"Done\" } },
      \"Completed\": { \"date\": { \"start\": \"$START\", \"end\": \"$TODAY\" } }
    }
  }"
```

Notion requires `start` when a range has an `end`, so always send both — that's why
step 2 reads the existing start. If the user also gives a score, add
`"Score": { "select": { "name": "⭐️⭐️⭐️⭐️⭐️" } }` (map "5 stars" → the emoji string).

### Generic Create / Update

For any other add or edit, build the `properties` object from the shapes in
`references/reading-list-schema.md`: `POST /v1/pages` with a `parent.database_id` to
create, `PATCH /v1/pages/<page_id>` to update. Default a plain "add to my list"
(without "starting to read") to `Status = Not started` with no `Completed` date.

## Guidelines

1. **Use the exact property names/types above** — `Name` (not "Title"), `Score` is a
   `select` of emoji (not a number), `Status`/`Score`/`Type` all have fixed option
   sets. Sending a wrong shape or unknown option yields a 400.
2. **Confirm ambiguous updates.** If a title matches multiple rows, ask which before
   patching.
3. **Confirm before bulk or destructive writes.** Adding one named book is fine;
   archiving/deleting rows or editing many at once should be confirmed first.
4. **Report what changed.** After a write, state the book and new values
   (e.g. "Marked *1984* as Done, ⭐️⭐️⭐️⭐️⭐️, completed 2026-07-29").
5. **Re-verify on 400.** If the schema seems to have changed, re-fetch it with
   `GET /v1/databases/$DB` and adjust.

## Error Handling

- **401 Unauthorized**: Invalid/expired `NOTION_API_KEY`.
- **404 Not Found**: The integration lost access to the database, or the id changed —
  re-run a `search` for "Reading list".
- **400 Bad Request**: Wrong property name/type or an unknown select option — check
  against the Schema section (or re-fetch the DB) and fix the payload.
- **429 Too Many Requests**: Back off and retry; Notion rate-limits ~3 req/sec.

## Setup Notes

`NOTION_API_KEY` is already set. To point this skill at a different database, either
edit the `Database ID` above or search for the database by title:

```bash
curl -s -X POST 'https://api.notion.com/v1/search' \
  -H "Authorization: Bearer $NOTION_API_KEY" \
  -H "Notion-Version: 2022-06-28" \
  -H "Content-Type: application/json" \
  -d '{ "query": "Reading list", "filter": { "property": "object", "value": "database" } }'
```

If a fresh integration ever returns 404, connect it to the database in Notion:
open the database → `...` menu → **Connections** → add the integration.
