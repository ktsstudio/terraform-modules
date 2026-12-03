output "bucket" {
  value = yandex_storage_bucket.bucket.bucket
}

output "service-account-id" {
  value = yandex_iam_service_account.sa.id
}

output "access-key" {
  value = yandex_iam_service_account_static_access_key.sa-static-key.access_key
}

output "secret-key" {
  value     = yandex_iam_service_account_static_access_key.sa-static-key.secret_key
  sensitive = true
}
