# Project 48 — Multi-Team Enterprise Platform Monorepo (Hub Platform + Autonomous Team Units)

## Architecture
```text
live/
├── platform/core/       # Platform Team owns shared VPC + KMS KeyRing (CODEOWNERS: @platform-eng)
└── teams/
    ├── checkout/        # Checkout Team consumes shared VPC + KMS (CODEOWNERS: @team-checkout)
    └── analytics/       # Analytics Team consumes shared VPC + KMS (CODEOWNERS: @team-analytics)
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live

terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **Pair Folder Ownership with Git `CODEOWNERS`**: Platform engineers approve `live/platform/**` changes while product teams ship `live/teams/<team>/**` independently with zero central bottleneck!
- **Non-Overlapping CIDR Governance**: Centralized IPAM rules ensure `checkout` (`10.48.1.0/24`) and `analytics` (`10.48.2.0/24`) never collide inside the shared VPC.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
