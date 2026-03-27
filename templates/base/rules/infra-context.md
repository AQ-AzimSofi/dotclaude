---
paths:
  - "**/*.tf"
  - "**/*.tfvars"
  - "**/cdk/**"
  - "**/infra/**"
  - "**/deploy/**"
  - "**/pipeline/**"
  - "**/.github/workflows/**"
  - "**/Dockerfile"
  - "**/docker-compose*.yml"
---

Infrastructure context is documented in @.claude/infra.md -- read it before making infrastructure changes.
If .claude/infra.md does not exist or seems stale, suggest running /discover-infra to regenerate it.
