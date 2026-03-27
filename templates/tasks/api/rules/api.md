---
paths:
  - "**/routes/**"
  - "**/controllers/**"
  - "**/handlers/**"
  - "**/api/**"
  - "**/endpoints/**"
---

- Validate all external input at the boundary (request handlers). Trust nothing from the client.
- Return consistent error response shapes with status code, error code, and human-readable message.
- Use appropriate HTTP status codes: 201 for creation, 204 for deletion, 400 for validation, 404 for not found, 409 for conflict.
- Keep handlers thin: validate input, call service layer, format response. No business logic in handlers.
- Use middleware for cross-cutting concerns (auth, logging, rate limiting), not per-handler duplication.
- Paginate list endpoints by default. Never return unbounded result sets.
- Log request ID, method, path, status, and duration for every request. Redact sensitive fields.
