---
paths:
  - "**/*.tf"
  - "**/*.tfvars"
  - "**/*.tfvars.json"
  - "infra/**"
  - "terraform/**"
---

- Use modules for reusable infrastructure patterns. One module per logical resource group.
- Separate state per environment. Never share a single state file across dev/staging/prod.
- Use `terraform plan` before every apply. Never apply blindly.
- Define all environment-specific values in .tfvars files, never hardcode in .tf files.
- Use `locals` for computed values and naming conventions, not repeated expressions.
- Use `data` sources to reference existing resources instead of hardcoding ARNs/IDs.
- Tag all resources with: project, environment, owner, managed-by (terraform).
- Use `prevent_destroy` lifecycle rule on stateful resources (databases, S3 with data).
- Pin provider and module versions. Never use unpinned or latest.
- Outputs should expose only what other modules or consumers actually need.
- Use workspaces or directory-based separation for environments, not conditionals.
