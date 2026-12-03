locals {
  secret_info = "Этот секрет сгенерирован Terraform. Не редактируйте его вручную: следующий apply перезапишет значения."
}

resource "yandex_iam_service_account" "sa" {
  name = var.name
}

resource "yandex_iam_service_account_static_access_key" "sa-static-key" {
  service_account_id = yandex_iam_service_account.sa.id
  description        = "static access key for object storage"
}

resource "vault_generic_secret" "keys" {
  path                = var.vault-path
  delete_all_versions = true

  data_json = <<EOT
{
  "_info": "${local.secret_info}",
  "${var.vault_key_bucket}": "${var.name}",
  "${var.vault_key_access_key}": "${yandex_iam_service_account_static_access_key.sa-static-key.access_key}",
  "${var.vault_key_secret_key}": "${yandex_iam_service_account_static_access_key.sa-static-key.secret_key}",
  "${var.vault_key_endpoint_url}": "${var.endpoint_url}",
  "${var.vault_key_region}": "${var.region}"
}
EOT
}

resource "yandex_storage_bucket" "bucket" {
  bucket                = var.name
  default_storage_class = var.default_storage_class
  tags                  = var.tags

  grant {
    id          = yandex_iam_service_account.sa.id
    type        = "CanonicalUser"
    permissions = ["READ", "WRITE"]
  }

  dynamic "grant" {
    for_each = var.public_access ? [1] : []

    content {
      type        = "Group"
      permissions = ["READ"]
      uri         = "http://acs.amazonaws.com/groups/global/AllUsers"
    }
  }


  dynamic "cors_rule" {
    for_each = var.cors_rules

    content {
      allowed_headers = cors_rule.value.allowed_headers
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      expose_headers  = cors_rule.value.expose_headers
      max_age_seconds = cors_rule.value.max_age_seconds
    }
  }

  lifecycle_rule {
    abort_incomplete_multipart_upload_days = var.delete_incomplete_multipart_upload_days
    enabled                                = var.delete_incomplete_multipart_upload_days_enabled
    id                                     = "удаление незавершенных загрузок"
  }
  dynamic "lifecycle_rule" {
    for_each = var.enable_expiration_rule ? [1] : []

    content {
      id      = "everything"
      prefix  = ""
      enabled = true

      expiration {
        days = var.expiration_days
      }
    }
  }

  # filter.and.prefix matches how Yandex stores rules (not a top-level prefix).
  dynamic "lifecycle_rule" {
    for_each = var.expiration_prefix_rules

    content {
      id      = lifecycle_rule.value.id
      enabled = true

      filter {
        and {
          prefix = lifecycle_rule.value.prefix
        }
      }

      expiration {
        days = lifecycle_rule.value.days
      }
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_transition_rules

    content {
      id      = lifecycle_rule.value.name
      enabled = lifecycle_rule.value.enabled
      transition {
        days          = lifecycle_rule.value.days
        storage_class = lifecycle_rule.value.storage_class
      }
    }
  }
}

resource "yandex_storage_bucket_iam_binding" "iam" {
  for_each = {
    for role, members in var.iam_bindings : role => members
    if length(members) > 0
  }

  bucket  = yandex_storage_bucket.bucket.bucket
  role    = each.key
  members = each.value
}
