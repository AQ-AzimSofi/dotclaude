---
paths:
  - "**/*.test.tsx"
  - "**/*.spec.tsx"
---

# Testing Strategy (React / Frontend)

Extends the base testing strategy. See @rules/testing.md for fundamentals.

## Do Not Test

- Third-party library internals (React Router, Jotai, etc.)

## Testing Library Query Priority

Use queries in this order. Only fall through to the next when the previous is not applicable.

1. Accessible to everyone: `getByRole` > `getByLabelText` > `getByPlaceholderText` > `getByText` > `getByDisplayValue`
2. Semantic queries: `getByAltText` > `getByTitle`
3. Last resort: `getByTestId`

## State Management

If the state library uses a Provider pattern (Jotai, Zustand context, Redux), wrap components with the real Provider in tests. Do not mock state management.

## API Mocking

Use MSW (Mock Service Worker) for mocking HTTP requests. Do not mock fetch/axios directly.

## Date/Time

If behavior depends on the current date/time, use `vi.useFakeTimers()` (Vitest) or equivalent to pin the clock.
