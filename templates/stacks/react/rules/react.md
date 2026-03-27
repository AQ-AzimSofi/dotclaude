---
paths:
  - "**/*.tsx"
  - "**/*.jsx"
---

- Prefer function components with hooks over class components.
- Extract custom hooks when state logic is reused across 2+ components.
- Keep components under 150 lines. Split into smaller components or extract hooks when they grow.
- Colocate component, styles, types, and tests in the same directory.
- Avoid prop drilling beyond 2 levels -- use context or composition (children/render props) instead.
- Use `key` props on list items with stable identifiers, never array indices for dynamic lists.
- Memoize with useMemo/useCallback only when there's a measured performance problem, not preemptively.
- Prefer controlled components over uncontrolled for form inputs.
