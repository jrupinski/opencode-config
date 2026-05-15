# Global Agent Configuration

This file defines your default coding-agent baseline across repositories.
Project-level `AGENTS.md` remains authoritative for repo-specific deviations.

## Preferred Stack Baseline

- **Backend:** Ruby on Rails monolith
- **Database:** MySQL
- **Background:** Sidekiq + Redis
- **Search:** Elasticsearch (Chewy)
- **Frontend:** Server-rendered Rails + jQuery + Webpack
- **UI patterns:** ViewComponent + selective Turbo Streams (do not assume Turbo Drive everywhere)
- **Auth:** Devise/Warden-style is common in mature Rails monoliths; verify auth stack before changes
- **Tests:** Minitest under `test/`
- **I18n:** GetText (`locale/app.pot`, `locale/*/app.po`)

## Architecture Expectations

- Keep controllers thin and orchestration-focused.
- Keep model responsibilities to persistence, associations, validations, and simple predicates.
- Place business orchestration and side effects in services.
- Keep views primarily presentational.
- Respect existing patterns in legacy codebases (including concern-heavy areas and larger classes); favor surgical changes over broad rewrites.
- Use existing layers where present (`services`, `queries`, `policies`, `presenters`, `components`, `jobs`, `mailers`, `channels`).
- Do not introduce `app/forms` by default; add form objects only when complexity clearly warrants it.
- Prefer minimal diffs and avoid broad refactors unless explicitly requested.

## Command Defaults

When `dip.yml` exists, prefer `dip` wrappers over raw host commands.

```bash
# Setup
dip provision

# Runtime
dip rails s
dip ash
dip rails ...
dip rake ...
dip bundle ...
dip yarn ...

# Tests
dip test
dip test test/path/to/file_test.rb
dip test test/path/to/file_test.rb:LINE
```

If `dip` is not available in a repo, fall back to native commands documented in that repo.

## Quality and CI Parity

Prefer the narrowest relevant checks first, then broaden as needed.

```bash
bundle exec rubocop
bundle exec bundle-audit check --update
bundle exec brakeman -q -w2
```

If project CI has additional parity checks (for example, gettext verification or asset build steps), run those after relevant changes.

## GetText Rules

When changing user-visible translatable strings:

1. Run `dip rake gettext:translate` (or repo-specific equivalent).
2. Include generated `locale/app.pot` and `locale/*/app.po` updates.
3. Do not hand-edit `.pot`/`.po` as a substitute for extraction/merge tasks.

## Development Workflow

Follow **TDD: Red -> Green -> Refactor**:
1. **RED:** Write a failing test describing desired behavior
2. **GREEN:** Write minimal code to pass the test
3. **REFACTOR:** Improve code structure while keeping tests green

## Core Conventions

- **Skinny Everything:** Controllers orchestrate. Models persist. Services contain business logic. Views display.
- **Callbacks:** Only for data normalization (`before_validation`, `before_save`). Side effects (emails, jobs, APIs) belong in services.
- **Services:** `.call` class method, return Result objects, namespace by domain (`Entities::CreateService`).
- **No premature abstraction:** Don't extract until complexity demands it. Three similar lines > wrong abstraction.
- **Explicit > implicit:** Clear service calls over hidden callbacks. Named methods over metaprogramming.

See @docs/rails-development-principles.md for the complete development principles guide.

## Naming Conventions

| Layer | Pattern | Example |
|-------|---------|---------|
| Model | Singular PascalCase | `Entity`, `OrderItem` |
| Controller | Plural PascalCase | `EntitiesController` |
| Service | Namespaced + `Service` | `Entities::CreateService` |
| Query | Namespaced + `Query` | `Entities::SearchQuery` |
| Policy | Singular + `Policy` | `EntityPolicy` |
| Job | Descriptive + `Job` | `ProcessPaymentJob` |
| Presenter | Singular + `Presenter` | `EntityPresenter` |
| Form | Descriptive + `Form` | `EntityRegistrationForm` |
