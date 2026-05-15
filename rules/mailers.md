---
paths:
  - "app/mailers/**/*.rb"
  - "app/views/**/*_mailer/**/*.erb"
  - "test/mailers/**/*.rb"
---

# Mailer Conventions

- Always provide both HTML and text templates
- Use `deliver_later` (async via Solid Queue), never `deliver_now` in controllers
- Create mailer previews in `test/mailers/previews/`
- Test with Minitest mailer assertions and ActiveJob helpers
- Keep mailer logic minimal -- formatting belongs in presenters
