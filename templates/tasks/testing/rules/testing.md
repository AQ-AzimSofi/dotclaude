---
paths:
  - "**/*.test.*"
  - "**/*.spec.*"
  - "**/__tests__/**"
  - "**/test/**"
  - "**/tests/**"
---

# Testing Strategy (Base)

Language/framework-agnostic testing rules. Stack-specific additions are in separate rule files.

## Test Classification

Use Google test sizes (Small / Medium / Large), not "unit / integration / E2E" (these terms have inconsistent definitions across teams).

- Small: single process, no I/O, fast
- Medium: may use local services (DB container, file system)
- Large: full system, real external dependencies

Reference: https://testing.googleblog.com/2010/12/test-sizes.html

## Scope

- Test behavior, not implementation details.
- Never test private methods or unexported functions.
- Never make something public just to test it.

## Assertions

One assertion per test case. Avoids assertion roulette (earlier assertion masks later failures).

## Test Doubles

Use real implementations, not test doubles.

Exceptions:
- Web APIs / external HTTP services: use a mock server (e.g., MSW, WireMock)
- Database: use a test DB container, never the production database
- Date/time: use the test framework's fake timers / clock

## Colocation

Test files are co-located with the source file they test, in the same directory.

## Test Case Naming

Given-When-Then pattern. Express at the specification level, not implementation level. Non-programmers should be able to understand the test name.

```ts
// Bad (implementation detail)
test("calculateTax is called")
test("status field is set to 'active'")
// Good (specification level)
test("when a discount coupon is applied, the tax-inclusive price reflects the discount")
test("when email is verified, the user becomes active")
```

## Test Case Count

Keep test cases to the minimum necessary. Use equivalence partitioning and boundary analysis to decide what to test.

## Test Structure

- Class under test: 3 levels max (class -> method -> test case)
- Function under test: 2 levels (function -> test case). Allow 3 levels only when preconditions or state significantly change behavior.
- Max 3 levels of `describe` nesting.
