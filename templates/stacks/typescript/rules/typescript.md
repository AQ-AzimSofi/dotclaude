---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
---

## Strict Mode

Prefer strict mode. Use `noUncheckedIndexedAccess` and `exactOptionalPropertyTypes` when available.

## No `any`

Never use `any`. Never use linter ignore comments to allow `any`.

```ts
// Bad
const data: any = fetchData();
// Good
const data: UserData = fetchData();
// OK (type guard parameter)
function isUser(value: unknown): value is User { ... }
```

## Constrained Types

Use union/literal types for constrained values instead of bare `string` or `number`.

```ts
// Bad
function setStatus(status: string) {}
// Good
type Status = "active" | "inactive" | "pending";
function setStatus(status: Status) {}
```

## Interface vs Type

Prefer `interface` for object shapes that may be extended. Use `type` for unions and intersections.

## Readonly

Prefer `readonly` arrays and properties unless mutation is required by the API.

## Discriminated Unions

Use discriminated unions over optional fields when an object has distinct states.

```ts
// Bad
interface Result {
  data?: User;
  error?: string;
  loading?: boolean;
}
// Good
type Result =
  | { status: "loading" }
  | { status: "success"; data: User }
  | { status: "error"; error: string };
```

## Linter/Formatter Compliance

Follow the project's static analysis rules (tsconfig.json, biome.json / eslint config). Fix violations, do not suppress them.
