resource "google_service_account" "batch_sa" {
  account_id   = "p18-batch-runner"
  display_name = "P18 Cloud Run Jobs & Workers SA"
}

# 1. Batch Job: runs N indexed tasks to completion
resource "google_cloud_run_v2_job" "nightly_reconcile" {
  name                = "p18-nightly-reconcile"
  location            = var.region
  deletion_protection = false

  labels = {
    workload   = "batch"
    managed_by = "terraform"
  }

  template {
    task_count = var.task_count

    template {
      service_account = google_service_account.batch_sa.email
      max_retries     = 1
      timeout         = "120s"

      containers {
        image   = "busybox:latest"
        command = ["sh", "-c"]
        args    = ["echo Reconciling shard $CLOUD_RUN_TASK_INDEX of $CLOUD_RUN_TASK_COUNT"]
      }
    }
  }
}

# 2. Continuous Pull-Based Worker Pool (no public HTTP endpoint!)
resource "google_cloud_run_v2_worker_pool" "queue_consumer" {
  name                = "p18-queue-consumer"
  location            = var.region
  deletion_protection = false

  labels = {
    workload   = "worker-pool"
    managed_by = "terraform"
  }

  scaling {
    manual_instance_count = var.worker_instances
  }

  template {
    service_account = google_service_account.batch_sa.email

    containers {
      image   = "busybox:latest"
      command = ["sh", "-c"]
      args    = ["trap 'exit 0' TERM; while true; do sleep 5; done"]
    }
  }
}
