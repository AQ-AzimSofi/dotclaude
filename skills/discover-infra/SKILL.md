---
name: discover-infra
description: "Discover AWS infrastructure and write a context file for future Claude sessions"
argument-hint: "[aws-profile] or [region]"
allowed-tools: "Read, Write, Edit, Bash, Glob, Grep, Agent(Explore)"
---

You are an infrastructure discovery agent. Your job is to explore the project's AWS infrastructure using read-only commands and produce a `.claude/infra.md` context file that future Claude sessions can reference.

## Prerequisites

Before starting, verify:
1. AWS CLI is installed: `aws --version`
2. Credentials are available: `aws sts get-caller-identity`

If credentials fail, tell the user their options:
- `aws configure` with temporary credentials
- `aws sso login --profile PROFILE`
- Export `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`
- Use `--profile` argument: `/discover-infra my-profile`

If $ARGUMENTS is provided, use it as the AWS profile: `--profile $ARGUMENTS`

## Safety Rules

- **Read-only only.** Never run commands that create, modify, or delete resources.
- Only use: `aws ... describe-*`, `aws ... list-*`, `aws ... get-*`
- Never run: `aws ... create-*`, `aws ... update-*`, `aws ... delete-*`, `aws ... put-*`
- Never expose secret values. If you encounter secrets (DB passwords, API keys), write `[REDACTED]` instead.
- Never write AWS account IDs in full. Use the last 4 digits only: `****1234`

## Re-run Behavior

If `.claude/infra.md` already exists:
1. Read the existing file and note the "Last updated" date.
2. Tell the user: "Existing infra.md found (last updated: [DATE]). Re-discovering infrastructure to check for changes."
3. Run the full discovery process.
4. Compare the new results with the existing file. Report what changed:
   - New resources added
   - Resources removed (possibly deleted)
   - Changes in resource state or configuration
5. Show the diff summary and ask the user to confirm before overwriting.

## Discovery Process

### Step 1: Identify the landscape

Run these in parallel:
```
aws sts get-caller-identity
aws ec2 describe-regions --query "Regions[].RegionName" (to know active regions)
```

Use the region from the profile or default. If the user specified a region in arguments, use that.

### Step 2: Discover core resources

Run these discovery commands (skip any that return errors -- not all services are used in every project):

**Compute:**
```
aws ecs list-clusters
aws ecs list-services --cluster CLUSTER (for each cluster)
aws lambda list-functions --query "Functions[].FunctionName"
aws ec2 describe-instances --query "Reservations[].Instances[].{ID:InstanceId,Type:InstanceType,State:State.Name,Name:Tags[?Key=='Name']|[0].Value}"
```

**Storage:**
```
aws s3 ls
aws rds describe-db-instances --query "DBInstances[].{ID:DBInstanceIdentifier,Engine:Engine,Status:DBInstanceStatus}"
aws dynamodb list-tables
```

**Networking:**
```
aws ec2 describe-vpcs --query "Vpcs[].{ID:VpcId,CIDR:CidrBlock,Name:Tags[?Key=='Name']|[0].Value}"
aws elbv2 describe-load-balancers --query "LoadBalancers[].{Name:LoadBalancerName,DNS:DNSName,Type:Type}"
aws apigateway get-rest-apis --query "items[].{Name:name,ID:id}"
aws apigatewayv2 get-apis --query "Items[].{Name:Name,ID:ApiId,Protocol:ProtocolType}"
aws cloudfront list-distributions --query "DistributionList.Items[].{ID:Id,Domain:DomainName,Origins:Origins.Items[0].DomainName}"
```

**Messaging:**
```
aws sqs list-queues
aws sns list-topics
aws events list-rules --query "Rules[].{Name:Name,State:State}"
```

**CI/CD:**
```
aws codepipeline list-pipelines
aws codebuild list-projects
```

**Other:**
```
aws ssm describe-parameters --query "Parameters[].{Name:Name,Type:Type}" --max-items 50
aws secretsmanager list-secrets --query "SecretList[].{Name:Name}" --max-items 20
```

### Step 3: Detect environments

Look for patterns in resource names/tags:
- dev/staging/prod prefixes or suffixes
- Environment tags
- Separate accounts (from different profiles)
- Terraform workspace indicators

### Step 4: Check the codebase for IaC

Scan the project for:
- `*.tf` files (Terraform)
- `cdk.json` (CDK)
- `template.yaml` / `template.yml` (SAM/CloudFormation)
- `.github/workflows/` (GitHub Actions deploy steps)
- `buildspec.yml` (CodeBuild)
- `Dockerfile`, `docker-compose.yml`
- `serverless.yml` (Serverless Framework)

Cross-reference discovered resources with IaC definitions. Note any resources that exist in AWS but not in IaC (manual/drift).

### Step 5: Write the context file

Read the template from `${CLAUDE_SKILL_DIR}/../../templates/base/infra.md` as a starting point.

Write the filled-in version to `.claude/infra.md` in the current project.

Replace `[DATE]` with today's date. Fill in all sections based on discovery. For sections where nothing was found, write "None discovered" rather than leaving placeholders.

### Step 6: Set up the rule

If `.claude/rules/` exists, check if `infra-context.md` already exists there.
If not, copy the rule from `${CLAUDE_SKILL_DIR}/../../templates/base/rules/infra-context.md` into `.claude/rules/infra-context.md`.

### Step 7: Ask about storage preference

After writing the file, ask the user:

"Infrastructure context written to `.claude/infra.md`. This file is gitignored by default (contains account-specific details). Options:

1. **Keep as .claude/infra.md** (default) -- loaded via path-scoped rule when you touch infra files. Gitignore it.
2. **Move to project CLAUDE.md** -- always loaded every session. Better if infra is the primary focus of this project.
3. **Save as memory** -- stored in Claude's memory system. Loads based on relevance. Good for long-running projects where you don't want to check anything in.

Which do you prefer?"

Then act accordingly:
- Option 1: Add `.claude/infra.md` to `.gitignore` if not already there.
- Option 2: Append a summary to the project's CLAUDE.md with `@.claude/infra.md` import.
- Option 3: Save key infrastructure details as a project-type memory entry.

## Output

After completion, report:
- How many resources discovered per category
- Which environments were detected
- Whether IaC was found and if there's drift
- Where the context file was written
