---
description: >-
  Guides Test-Driven Development workflow with Red-Green-Refactor cycle.
  Use when the user wants to implement a feature using TDD, write tests first,
  follow test-driven practices, or mentions red-green-refactor.
---

# TDD Cycle Skill

## Overview

Guides the Red-Green-Refactor TDD cycle: write a failing test describing desired behavior,
implement the minimum code to pass it, then improve the code while keeping tests green.
See `references/testing-patterns.md` for code examples, common patterns, and anti-patterns.

## Test Type Selection

| Test Type | Use For | Location |
|-----------|---------|----------|
| Model test | Validations, scopes, instance methods | `test/models/` |
| Integration test | API endpoints, HTTP responses | `test/controllers/` |
| System test | Full user flows with JavaScript | `test/system/` |
| Service test | Business logic, complex operations | `test/services/` |
| Job test | Background job behavior | `test/jobs/` |

## Workflow Steps

1. **Choose Test Type** -- Pick the appropriate test type from the table above based on what you are testing.
2. **Write Failing Test (RED)** -- Write a test that describes the desired behavior. Follow the structure template in the references file.
3. **Verify Failure** -- Run `bin/rails test path/to/test.rb`. The test must fail with a clear message. If it passes immediately, either the behavior already exists or the test is wrong.
4. **Implement Minimal Code (GREEN)** -- Write the minimum code to make the test pass. No optimization, no extra edge-case handling, no refactoring yet.
5. **Verify Pass** -- Run the test again. It must pass. If it fails, read the error, fix the implementation (not the test unless it was wrong), and re-run.
6. **Refactor** -- Improve the code one change at a time: extract methods, improve naming, remove duplication, simplify logic. Run tests after each change. Undo if tests fail.
7. **Final Verification** -- Run all related tests. All must pass. If any fail, undo recent changes and try a different approach.

## Good Test Characteristics

- **One behavior per test**: each `test` block tests one thing
- **Clear description**: reads like a sentence with `describe`/`context`
- **Minimal setup**: only create data needed for the specific test
- **Fast execution**: prefer fixtures and minimal setup, mock external services
- **Independent**: tests do not depend on order or shared state

## Refactoring Targets

- Extract methods: long methods into smaller focused methods
- Improve naming: unclear names into intention-revealing names
- Remove duplication: repeated code into shared abstractions
- Simplify logic: complex conditionals into cleaner patterns

## Refactoring Rules

1. Make ONE change at a time
2. Run tests after EACH change
3. If tests fail, undo and try a different approach
4. Stop when code is clean -- do not over-engineer
