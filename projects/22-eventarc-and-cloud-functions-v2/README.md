# Project 22 — Event-Driven GCP: Eventarc Triggers & Cloud Functions v2

## Learning Objectives
- Wire Pub/Sub → Eventarc → Cloud Run v2 using binary-mode CloudEvents (`google.cloud.pubsub.topic.v1.messagePublished`).
- Provision Gen2 Cloud Functions (`google_cloudfunctions2_function`) against `floci-gcp`'s `cloudfunctions2_custom_endpoint`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect the Eventarc trigger and Gen2 function in floci-gcp:
curl -s "http://localhost:4588/v1/projects/floci-local/locations/us-central1/triggers" | jq '.triggers[].name'
curl -s "http://localhost:4588/v2/projects/floci-local/locations/us-central1/functions" | jq '.functions[] | {name, state, url}'
```

## Expert Solution Points
- **Explicit `transport.pubsub.topic`**: Always pass the existing topic ID in `transport { pubsub { topic = ... } }` so Terraform retains ownership of topic retention, KMS, and IAM instead of letting Eventarc auto-create an unmanaged topic.
- **Control Plane vs Runtime**: In `floci-gcp`, Eventarc delivers real CloudEvents to Cloud Run services, while Cloud Functions v2 emulates the full control-plane lifecycle (metadata, revisions, IAM, signed upload/download URLs) without building function runtimes.

## Cleanup
```bash
terraform destroy -auto-approve
```
