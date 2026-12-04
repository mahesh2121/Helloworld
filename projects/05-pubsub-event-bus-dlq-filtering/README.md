# Project 05 — Cloud Pub/Sub Event Bus, DLQ, Attribute Filtering & IAM

## Learning Objectives
- Provision production-grade Pub/Sub topics with retention policies, exponential retry backoff, and Dead-Letter Queue (DLQ) routing.
- Use Pub/Sub subscription attribute filters (`filter = "attributes.priority = "high""`) so consumers only process relevant events.
- Exercise Floci-GCP's real Pub/Sub publish + pull pipeline after `terraform apply`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Publish a high-priority message directly to floci-gcp REST API!
curl -s -X POST "http://localhost:4588/v1/projects/floci-local/topics/p05-orders-events:publish"   -H "Content-Type: application/json"   -d '{"messages":[{"data":"eyJvcmRlcklkIjoiMTAwMSJ9","attributes":{"priority":"high"}}]}' | jq .

# Pull from the filtered priority subscription!
curl -s -X POST "http://localhost:4588/v1/projects/floci-local/subscriptions/p05-orders-priority-sub:pull"   -H "Content-Type: application/json"   -d '{"maxMessages":5}' | jq .
```

## Expert Solution Points
- **Prevent Silent Subscription Deletion**: GCP defaults subscription `expiration_policy.ttl` to 31 days of inactivity. Always set `expiration_policy { ttl = "" }` for critical low-traffic or DLQ subscriptions!
- **Immutable `filter` Attribute**: Changing a Pub/Sub subscription's `filter` forces replacement in GCP — plan consumer drain carefully in production.
- **ETag-Safe Multi-Member IAM**: Multiple `google_pubsub_topic_iam_member` resources safely execute `getIamPolicy → merge → setIamPolicy` without overwriting one another.

## Cleanup
```bash
terraform destroy -auto-approve
```
