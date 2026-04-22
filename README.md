# discourse-qotd

Schedule and publish a daily **Question of the Day** on a Discourse forum.

## Features

- Queue page at `/qotd` for staff and members of configurable groups.
- Two boilerplate templates (**topic title** and **post body**) with `{{question}}` and `{{hint}}` placeholders.
- Editable publishing settings (daily post time in UTC, category, tags) surfaced on the queue page — no admin-console digging required.
- Table of upcoming QOTDs with:
  - status / date (with relative "in 3 days" hint) / question preview
  - inline expand-to-edit with Save, **Fire now**, Delete
  - reorder via up/down arrows (dates shift accordingly)
  - per-row trash icon (hidden on published entries)
- **New entry** opens a Discourse modal for entering the question and optional hint.
- **Ask AI** button uses a Discourse AI **Agent** to propose new QOTDs, seeded with the N most recent published entries as context. Suggestions are returned as prose for a human to skim — no JSON coupling.
- Daily scheduled Sidekiq job (`Jobs::PublishQotd`, every 5 min, gated by `qotd_post_time`) publishes the entry due today as a Topic in the configured category with configured tags.

## Installation

Standard Discourse plugin install via `app.yml`:

```yaml
hooks:
  after_code:
    - exec:
        cd: $home/plugins
        cmd:
          - git clone https://github.com/ScottMastro/discourse-qotd.git
```

Then `./launcher rebuild app`. The `qotd_entries` table migration runs automatically.

## Configuration

1. Toggle `qotd_enabled` in **Admin → Settings → QOTD**.
2. Set `qotd_allowed_groups` for non-staff access (staff always allowed).
3. (Optional) Install/enable the **Discourse AI** plugin, create an **Agent** under `/admin/plugins/discourse-ai/ai-agents`, and paste its numeric id into `qotd_ai_agent_id`.
4. Visit `/qotd` to set the publishing settings (time, category, tags) and author the templates.

## Site settings

| Setting | Purpose |
|---|---|
| `qotd_enabled` | Master switch. |
| `qotd_allowed_groups` | Groups (besides staff) that can access `/qotd`. |
| `qotd_post_time` | Daily `HH:MM` (UTC) when the job publishes. *(Hidden — edited on `/qotd`.)* |
| `qotd_category_id` | Category topics are posted in. *(Hidden — edited on `/qotd`.)* |
| `qotd_default_tags` | Tags applied to each topic. *(Hidden — edited on `/qotd`.)* |
| `qotd_template` | Post body template. *(Hidden — edited on `/qotd`.)* |
| `qotd_title_template` | Topic title template (default `QOTD: {{question}}`). *(Hidden — edited on `/qotd`.)* |
| `qotd_ai_agent_id` | Discourse AI Agent used by the Ask AI button. |
| `qotd_ai_history_samples` | Recent QOTDs sent as context (default 5). |
| `qotd_ai_suggestions_count` | How many suggestions to request (default 3). |

## Dependencies

- **Discourse AI plugin** — required only for the *Ask AI* feature. Everything else works without it.

## Development

```sh
# Lint
bin/lint --fix plugins/discourse-qotd

# Specs
bin/rspec plugins/discourse-qotd/spec
```

## License

MIT
