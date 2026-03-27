## Nesting

if nesting max 1 level deep. Use early returns.

```ts
// Bad
if (a) { if (b) { doSomething(); } }
// Good
if (!a) return;
if (!b) return;
doSomething();
```

## Reassignment

No variable or property reassignment. Treat values as immutable. Use `const` always.

## Parameters

Max 3 function parameters. Use an object parameter beyond that. React props are exempt.

## Thin Wrappers

No wrapper functions that just delegate to another call or access a property.

## Duplication

Extract after 3 occurrences. For domain-critical logic (tax, auth, validation), extract after 2.
Exception: identical code serving different purposes that may diverge -- do not extract.

## Comments

Comments explain intent and rationale only, not what the code does.
Exception: genuinely complex logic where intent alone is not enough.
