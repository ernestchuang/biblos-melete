# Biblos Melete — Custom Reading Plan Format

Create your own Bible reading plans and import them into [Biblos Melete](https://github.com/ernestchuang/biblos-melete).

## Quick Start

1. Create a JSON file following the schema below
2. In the app, go to **Settings → Import Plan**
3. Select your `.json` file — the app validates it before importing

## Schema

```json
{
  "id": "my-plan-unique-id",
  "name": "My Reading Plan",
  "description": "A short description of the plan",
  "kind": "custom",
  "author": "Your Name",
  "created": "2026-01-01T00:00:00Z",
  "schedule": [
    {
      "day": 1,
      "readings": [
        { "book": "Genesis", "chapter": 1 },
        { "book": "Genesis", "chapter": 2 }
      ]
    },
    {
      "day": 2,
      "readings": [
        { "book": "Genesis", "chapter": 3 }
      ]
    }
  ]
}
```

## Field Reference

### Required Fields

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Unique identifier (e.g., `"my-plan-1234"`) |
| `name` | string | Display name shown in the app |
| `description` | string | Short description of the plan |
| `kind` | string | Must be `"custom"` |
| `schedule` | array | Array of daily schedule entries (see below) |

### Optional Fields

| Field | Type | Description |
|-------|------|-------------|
| `author` | string | Plan author name |
| `created` | string | ISO 8601 timestamp |
| `frequency` | string | Descriptive frequency (e.g., `"5 days/week"`) |
| `lists` | array | For multi-track plans (see [Multi-List Plans](#multi-list-plans)) |

### Schedule Entry

Each entry in the `schedule` array represents one day of reading:

```json
{
  "day": 1,
  "readings": [
    { "book": "Matthew", "chapter": 1 }
  ]
}
```

| Field | Type | Description |
|-------|------|-------------|
| `day` | number | Day number (1-indexed, descriptive only — actual tracking uses array order) |
| `readings` | array | One or more Bible selections for this day |

### Bible Selection (Reading)

Each reading specifies a passage at various levels of granularity:

```json
// Full chapter
{ "book": "Genesis", "chapter": 1 }

// Chapter range (e.g., Genesis 1–3)
{ "book": "Genesis", "chapter": 1, "endChapter": 3 }

// Verse range within a chapter (e.g., Luke 1:1-38)
{ "book": "Luke", "chapter": 1, "startVerse": 1, "endVerse": 38 }
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `book` | string | Yes | Canonical book name (see [Valid Book Names](#valid-book-names)) |
| `chapter` | number | Yes | Chapter number (1-indexed) |
| `endChapter` | number | No | End chapter for multi-chapter ranges |
| `startVerse` | number | No | Start verse for sub-chapter ranges |
| `endVerse` | number | No | End verse for sub-chapter ranges |

## Multi-List Plans

For plans with multiple independent reading tracks (like reading OT and NT in parallel), use the `lists` field. When `lists` is present, the top-level `schedule` should be an empty array.

```json
{
  "id": "parallel-ot-nt",
  "name": "OT & NT in Parallel",
  "description": "Read Old and New Testament simultaneously",
  "kind": "custom",
  "schedule": [],
  "lists": [
    {
      "id": 0,
      "name": "Old Testament",
      "color": "bg-blue-500",
      "schedule": [
        { "day": 1, "readings": [{ "book": "Genesis", "chapter": 1 }] },
        { "day": 2, "readings": [{ "book": "Genesis", "chapter": 2 }] }
      ]
    },
    {
      "id": 1,
      "name": "New Testament",
      "color": "bg-red-500",
      "schedule": [
        { "day": 1, "readings": [{ "book": "Matthew", "chapter": 1 }] },
        { "day": 2, "readings": [{ "book": "Matthew", "chapter": 2 }] }
      ]
    }
  ]
}
```

### List Fields

| Field | Type | Description |
|-------|------|-------------|
| `id` | number | List index (0-based) |
| `name` | string | Display name for this track |
| `color` | string | Tailwind CSS color class (e.g., `"bg-indigo-500"`) |
| `schedule` | array | Schedule entries for this track (same format as top-level) |

**Available colors:** `bg-indigo-500`, `bg-emerald-500`, `bg-amber-500`, `bg-rose-500`, `bg-cyan-500`, `bg-purple-500`, `bg-orange-500`, `bg-teal-500`

## Valid Book Names

Plans are validated against the 66 canonical Bible books. Names must match exactly (case-sensitive):

**Old Testament:** Genesis, Exodus, Leviticus, Numbers, Deuteronomy, Joshua, Judges, Ruth, 1 Samuel, 2 Samuel, 1 Kings, 2 Kings, 1 Chronicles, 2 Chronicles, Ezra, Nehemiah, Esther, Job, Psalms, Proverbs, Ecclesiastes, Song of Solomon, Isaiah, Jeremiah, Lamentations, Ezekiel, Daniel, Hosea, Joel, Amos, Obadiah, Jonah, Micah, Nahum, Habakkuk, Zephaniah, Haggai, Zechariah, Malachi

**New Testament:** Matthew, Mark, Luke, John, Acts, Romans, 1 Corinthians, 2 Corinthians, Galatians, Ephesians, Philippians, Colossians, 1 Thessalonians, 2 Thessalonians, 1 Timothy, 2 Timothy, Titus, Philemon, Hebrews, James, 1 Peter, 2 Peter, 1 John, 2 John, 3 John, Jude, Revelation

## Validation

The app validates your plan on import. Common errors:

- **Unknown book name** — check spelling and case (e.g., `"Psalms"` not `"Psalm"`)
- **Chapter out of range** — e.g., Genesis has 50 chapters, not 51
- **Verse out of range** — checked against actual verse counts per chapter
- **Missing required fields** — `id`, `name`, `description`, `kind`, `schedule`

## Examples

See the [`examples/`](./examples/) directory for ready-to-import plans:

- [`gospels-30-day.json`](./examples/gospels-30-day.json) — Read the four Gospels in 30 days
- [`psalms-proverbs-daily.json`](./examples/psalms-proverbs-daily.json) — Psalms & Proverbs in parallel tracks
