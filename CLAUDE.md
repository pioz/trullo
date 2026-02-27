# Trullo — Project Instructions

## Overview

Trullo is a Trello-style task manager. Users can create projects, invite members,
and manage tasks on a Kanban board with drag-and-drop support.

## Tech Stack

- **Framework**: Rails 8
- **Database**: SQLite3
- **Frontend**: Hotwire (Turbo + Stimulus) + importmap
- **CSS**: TailwindCSS
- **Rich text editor**: Action Text + Trix (no plain markdown)
- **File uploads**: Active Storage
- **Authentication**: Google OAuth only (omniauth-google-oauth2)
- **Authorization**: Pundit
- **Testing**: Minitest (Rails default)
- **Email preview (dev)**: letter_opener

## Theme

TailwindCSS with Catppuccin palette:
- **Light**: Catppuccin Latte
- **Dark**: Catppuccin Macchiato
- Toggle saved in `localStorage`, managed by a Stimulus `theme_controller`

## Coding Style

- **RuboCop**: enabled with `rubocop-rails`, default rules
- **Language**: all code, variable names, comments, and commit messages in **English**
- Flat UI, medium-large fonts, mobile-first

## Business Rules

- Tasks have three statuses: `todo -> in_progress -> done`
- Status can only advance forward (no going back)
- New tasks always start as `todo`
- Tasks are ordered by `position` then `created_at` (ascending) by default
- Drag & drop on the Kanban board enforces forward-only movement (invalid columns visually blocked)
- Only project members can see and manage tasks; non-members see nothing

## Invitations

- Owner invites users by email
- An `Invitation` record is created with a unique token
- `InvitationMailer` sends the link `GET /invitations/:token/accept`
- If the invitee is not logged in, the token is saved in `session[:pending_invitation_token]`
  and processed after Google OAuth login

## Key Gems

```ruby
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"
gem "pundit"
gem "rubocop", require: false
gem "rubocop-rails", require: false
gem "letter_opener", group: :development
```

## Repo

https://github.com/pioz/trullo
