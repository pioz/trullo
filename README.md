# Trullo

A Trello-style task manager built with Rails 8. Create projects, invite teammates, manage tasks on a Kanban board with drag-and-drop, and collaborate in real time.

## Features

- **Kanban board** — three columns (Todo / In Progress / Done), drag-and-drop with forward-only movement enforced both client- and server-side
- **List view** — alternative table-style view with toggleable status/label/assignee filters
- **Real-time updates** — Action Cable broadcasts refresh the board and task detail page live for all connected users
- **Task detail** — rich-text description (Action Text + Trix), file attachments (Active Storage), comments, labels, assignee
- **Labels** — `bug`, `feature`, `performance`, `refactor`, `sentry` with color-coded badges and client-side kanban filter
- **Assignee** — optional per-task assignment from project members; filter on the kanban/list
- **Invitations** — owner invites users by email; pending-token flow handles guests who aren't logged in yet
- **Authentication** — Google OAuth only (no passwords)
- **Authorization** — Pundit policies: only members see projects/tasks; only the task creator can edit or delete
- **Dark / Light theme** — Catppuccin Latte (light) / Macchiato (dark), toggled by a navbar button and persisted in `localStorage`
- **MCP server** — a standalone stdio server that exposes Trullo tools to AI agents (list projects, list/create tasks, add comments)

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Rails 8.1 |
| Database | SQLite3 (Solid Queue / Solid Cache / Solid Cable) |
| Frontend | Hotwire (Turbo + Stimulus) + importmap |
| CSS | TailwindCSS v4 — Catppuccin palette |
| Rich text | Action Text + Trix |
| File uploads | Active Storage |
| Auth | omniauth-google-oauth2 |
| Authorization | Pundit |
| Icons | lucide-rails |
| Drag & drop | SortableJS (via importmap) |
| Deployment | Kamal + Docker |

## Prerequisites

- Ruby 4.0.0 (managed via `mise` or `rbenv`)
- Bundler
- A Google OAuth application (Client ID + Secret)

## Setup

```bash
# 1. Clone and install dependencies
git clone https://github.com/pioz/trullo.git
cd trullo
bundle install

# 2. Set Google OAuth credentials
bin/rails credentials:edit
```

Add to the credentials file:

```yaml
google:
  client_id: "YOUR_CLIENT_ID"
  client_secret: "YOUR_CLIENT_SECRET"
```

```bash
# 3. Set up the database
bin/rails db:setup

# 4. Start the development server
bin/dev
```

Open <http://localhost:3000> and sign in with Google.

## MCP server (AI agent integration)

Trullo ships a [Model Context Protocol](https://modelcontextprotocol.io) server so AI assistants can create tasks and add comments.

### 1. Generate an API token

Sign in, then run:

```bash
bin/rails runner "puts User.find_by(email: 'you@example.com').api_token"
```

### 2. Configure your MCP client

**Claude Code** — run once from the project root:

```bash
claude mcp add trullo \
  -e TRULLO_API_TOKEN=your_api_token \
  -e TRULLO_BASE_URL=http://localhost:3000 \
  -- $(which ruby) /path/to/trullo/mcp/server.rb
```

Or add it manually to `.mcp.json`:

```json
{
  "mcpServers": {
    "trullo": {
      "type": "stdio",
      "command": "/path/to/ruby",
      "args": ["/path/to/trullo/mcp/server.rb"],
      "env": {
        "TRULLO_API_TOKEN": "your_api_token",
        "TRULLO_BASE_URL": "http://localhost:3000"
      }
    }
  }
}
```

### Available tools

| Tool | Description |
|---|---|
| `list_projects` | List all projects |
| `list_tasks` | List tasks in a project |
| `create_task` | Create a new task |
| `add_comment` | Add a comment to a task |

## Development

```bash
# Run tests
bin/rails test

# Lint
bundle exec rubocop

# Launch MCP server manually
bin/rails mcp:server
```

### Email previews

In development, outgoing emails (invitations) open automatically in the browser via `letter_opener`.

## Deployment

Trullo is configured for [Kamal](https://kamal-deploy.org) deployment:

```bash
kamal setup   # first deploy
kamal deploy  # subsequent deploys
```

See `.kamal/` for configuration.

## License

MIT
