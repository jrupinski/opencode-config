---
paths:
  - "test/**/*.rb"
---

# Testing Conventions

- TDD approach: RED (failing test) -> GREEN (minimal implementation) -> REFACTOR
- Prefer explicit setup in each test via `setup` and fixtures
- One behavior per `test` block
- Group related tests with clear names and helper methods
- Use fixtures instead of FactoryBot
- Use integration tests in `test/controllers/` for request flows
- Test authentication AND authorization in controller/integration tests
- Run `bundle exec rubocop -a` after writing tests
