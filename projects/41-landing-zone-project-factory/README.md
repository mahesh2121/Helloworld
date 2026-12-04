# Project 41 — GCP Landing Zone Project Factory

## Learning Objectives
- Build an automated **Project Factory** that vends standardized, isolated GCP tenant projects (`google_project`), attaches billing, activates approved APIs (`google_project_service`), creates a dedicated CI deployer SA, and provisions an audit bucket.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/tenants

terragrunt run --all apply --non-interactive
curl -s "http://localhost:4588/v1/projects" | jq '.projects[] | {projectId, name, labels}'
```

## Expert Solution Points
- **Vending Projects as Code**: In real GCP organizations, teams never create projects manually via Console. Every tenant project is vended via a Project Factory unit with uniform governance labels, approved APIs, and isolated CI deployer identities.
- **Keep Factory State Separate from Workload State**: Platform engineers own the Project Factory state; product teams deploy workloads into the vended project using the generated `deployer_sa_email`.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
