# DevSecOps pipeline for Amazon ECS (GitHub Actions)

Demo repository: a small Next.js + Express app deployed to **Amazon ECS Fargate**
by a GitHub Actions pipeline with security gates at every stage.

> Based on [HimanM/devsecops-aws-pipeline-githubactions](https://github.com/HimanM/devsecops-aws-pipeline-githubactions) (MIT).
> Changes: Amazon ECR with immutable tags, image scan **before** push, SonarQube Cloud + CodeQL + dependency review,
> split CI/deploy OIDC roles, actions pinned to commit SHA, no bot commits to `main`, region `ap-southeast-1`.

## Pipeline

```
push / PR
  └─ Secret scanning (Gitleaks)
       ├─ Lint & build (ESLint, next build, npm audit = report only)
       ├─ SAST (SonarQube Cloud quality gate)          + CodeQL (separate workflow)
       ├─ Dependency review (PR only, fail on HIGH)
       └─ Terraform fmt/validate ─ Checkov (IaC)
  └─ Image build ─ Trivy (block CRITICAL/HIGH) ─ push to ECR (main only, tag = git SHA)
  └─ Terraform plan ─ OPA/Conftest policies
  └─ Approval: environment "production" ─ Terraform apply (deploy role)
  └─ Drift detection (report only)
```

| Gate | Tool | On failure |
|---|---|---|
| Secrets | Gitleaks | block |
| Code quality / SAST | ESLint, SonarQube Cloud, CodeQL | block (quality gate) |
| Dependencies | dependency-review-action, npm audit | block on PR (HIGH+) / warn |
| Container image | Trivy | block CRITICAL/HIGH with a fix |
| Infrastructure as code | terraform validate, Checkov | block |
| Policy as code | OPA / Conftest (`policies/`) | block |
| Release | GitHub environment `production` | waits for reviewer |

## AWS access (OIDC, no access keys)

| Role | Who can assume (`sub` claim) | Permissions |
|---|---|---|
| `devsecops-ecs-demo-gha-ci` | `main` branch, pull requests | read-only + Terraform state + push to the 2 ECR repos |
| `devsecops-ecs-demo-gha-deploy` | jobs in environment `production` only | PowerUser + IAM limited to `devsecops-ecs-demo-*` roles |

## Setup

1. **Bootstrap (once, admin, local):**
   ```bash
   cd bootstrap && terraform init && terraform apply
   ```
   Creates the state bucket, GitHub OIDC provider, ECR repositories and the two roles.
2. **GitHub settings:**
   - Secrets: `AWS_CI_ROLE_ARN`, `AWS_DEPLOY_ROLE_ARN`, `SONAR_TOKEN` (optional)
   - Variable: `TF_STATE_BUCKET`
   - Environment `production` with required reviewers
   - Ruleset on `main`: require PR + status checks, block force push
3. Push to `main` → pipeline builds, scans, plans, waits for approval, deploys.

## Teardown

```bash
cd terraform && terraform init -backend-config="bucket=<TF_STATE_BUCKET>" && terraform destroy
cd ../bootstrap && terraform destroy
```

## License

MIT, see [LICENSE](LICENSE).
