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

No variable or property reassignment. Treat values as immutable.

```ts
// Bad
let result = fetchData();
result = transform(result);
// Good
const raw = fetchData();
const result = transform(raw);
```

## Parameters

Max 3 function parameters. Use an object parameter beyond that.
Exception: React props are exempt.

```ts
// Bad
function create(name: string, age: number, email: string, role: string) {}
// Good
function create(params: { name: string; age: number; email: string; role: string }) {}
```

## Thin Wrappers

No wrapper functions that just delegate to another call or access a property.

```ts
// Bad
const getUser = () => userService.getUser();
const getName = (user: User) => user.name;
// Good (call directly)
const user = userService.getUser();
const name = user.name;
```

## Duplication

Extract duplicated logic into functions after 3 occurrences. For domain-critical logic (tax, auth, validation), extract after 2.

```ts
// Bad
const priceA = amountA * TAX_RATE;
const priceB = amountB * TAX_RATE;
const priceC = amountC * TAX_RATE;
// Good
const withTax = (amount: number) => amount * TAX_RATE;
```

Exception: if identical code serves different purposes that may diverge in the future, do not extract (avoid coupling unrelated concerns).

## Comments

Comments explain intent and rationale only, not what the code does.

```ts
// Bad
// increment i
i++;
// Good
// wait for API rate limit to reset
await sleep(1000);
```

Exception: genuinely complex logic where intent alone is not enough to understand the code.
