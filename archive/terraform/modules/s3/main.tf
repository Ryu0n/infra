resource "aws_s3_bucket" "this" {
  for_each = { for idx, buck in var.buckets : idx => buck }

  bucket = each.key

  tags = {
    Name = each.key
  }
}

resource "aws_s3_bucket_cors_configuration" "this" {
  for_each              = { for idx, buck in var.buckets : idx => buck if buck.cors_rules != null }
  bucket                = aws_s3_bucket.this[each.key].id
  expected_bucket_owner = each.value.expected_bucket_owner


  dynamic "cors_rule" {
    for_each = each.value.cors_rules

    content {
      id              = try(cors_rule.value["id"], null)
      allowed_methods = cors_rule.value["allowed_methods"]
      allowed_origins = cors_rule.value["allowed_origins"]
      allowed_headers = try(cors_rule.value["allowed_headers"], null)
      expose_headers  = try(cors_rule.value["expose_headers"], null)
      max_age_seconds = try(cors_rule.value["max_age_seconds"], null)
    }
  }
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = { for idx, buck in var.buckets : idx => buck if length(buck.versioning) > 0 }

  bucket                = aws_s3_bucket.this[each.key].id
  expected_bucket_owner = each.value.expected_bucket_owner
  mfa                   = try(each.value.versioning["mfa"], null)

  versioning_configuration {
    status     = try(each.value.versioning["status"], "Enabled")
    mfa_delete = try(each.value.versioning["mfa_delete"], "Disabled")
  }
}

module "guardduty" {
  source = "git::https://github.com/Ryu0n/terrapo.git//modules/guardduty_s3_malware?ref=v1.0.38"

  for_each           = { for idx, buck in var.buckets : idx => buck if buck.guardduty_protection != null }
  name_prefix        = var.name_prefix
  name_prefix_region = var.name_prefix_region
  bucket_name        = aws_s3_bucket.this[each.key].id
  object_prefixes    = each.value.guardduty_protection.object_prefixes
  tagging_status     = each.value.guardduty_protection.tagging_status
}
