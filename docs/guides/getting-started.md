# Getting Started with Fursa

## Prerequisites

- Ruby 4.0.1 (see `.ruby-version`)
- PostgreSQL (running locally)
- Node.js (for Tailwind CSS CLI, if needed)

## Setup

```bash
# Install gems
bundle install

# Create and prepare database
bin/rails db:prepare

# Start the development server (Rails + Tailwind watcher)
bin/dev
```

The app will be available at `http://localhost:3000`.

## Tech Stack

| Component | Technology |
|-----------|-----------|
| Backend | Ruby on Rails 8.1.2 |
| Database | PostgreSQL |
| Frontend | Hotwire (Turbo + Stimulus) |
| Styling | Tailwind CSS v4 |
| Assets | Propshaft + Importmap |
| Background Jobs | Solid Queue |
| Caching | Solid Cache |
| WebSockets | Solid Cable |

## Key Conventions

- **No unnecessary gems** - Use Rails built-ins first
- **Hotwire for interactivity** - No JS frameworks (React, Vue, etc.)
- **Tailwind for styling** - Utility classes only
- **Service objects** for complex business logic (`app/services/`)
- **Policy objects** for authorization (`app/policies/`)
- **Presenters** for view logic (`app/presenters/`)
- **Minitest** for testing (Rails default)

## Useful Commands

```bash
bin/rails c              # Rails console
bin/rails db:migrate     # Run migrations
bin/rails test           # Run all tests
bin/rails test:system    # Run system tests
bin/rubocop              # Check code style
bin/rubocop -a           # Auto-fix style issues
bin/brakeman             # Security scan
bin/bundler-audit        # Gem vulnerability audit
```
