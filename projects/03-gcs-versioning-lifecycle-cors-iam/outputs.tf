output "bucket_name" {
  value = google_storage_bucket.media_archive.name
}

output "writer_sa_email" {
  value = google_service_account.media_writer.email
}

output "reader_sa_email" {
  value = google_service_account.media_reader.email
}
