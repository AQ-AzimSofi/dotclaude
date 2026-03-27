---
paths:
  - "infra/**"
  - "cdk/**"
  - "lib/**/*.ts"
  - "**/stacks/**"
---

- Use L2 constructs over L1 (Cfn*) constructs unless L2 doesn't expose needed properties.
- One stack per concern (networking, compute, storage, etc.). Use cross-stack references for dependencies.
- Parameterize environment-specific values via cdk.json context or environment variables, never hardcode.
- Use `RemovalPolicy.RETAIN` for stateful resources (databases, S3 buckets with data) in production.
- Tag all resources with project, environment, and owner tags.
- Prefer `grant*` methods over manually constructing IAM policies.
- Use `cdk diff` before every deploy to verify changes. Never deploy blindly.
- Keep construct IDs stable -- changing them causes resource replacement.
