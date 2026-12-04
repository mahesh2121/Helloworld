# Real end-to-end integration test applying against local floci-gcp (:4588)
# and auto-destroying all resources when the run completes!
run "apply_and_verify_against_floci_gcp" {
  command = apply

  variables {
    environment  = "stage"
    service_name = "inttest"
  }

  assert {
    condition     = output.bucket_name == "floci-local-p14-stage-inttest"
    error_message = "Unexpected bucket name returned by floci-gcp."
  }

  assert {
    condition     = output.topic_name == "p14-stage-inttest-events"
    error_message = "Unexpected Pub/Sub topic name returned by floci-gcp."
  }
}
