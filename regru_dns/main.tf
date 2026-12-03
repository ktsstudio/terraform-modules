resource "regru_dns_a_record" "A_record" {
  for_each = var.A
  zone     = var.zone
  name     = each.value.name
  records  = each.value.values
}

resource "regru_dns_aaaa_record" "AAAA_record" {
  for_each = var.AAAA
  zone     = var.zone
  name     = each.value.name
  records  = each.value.values
}

resource "regru_dns_cname_record" "CNAME_record" {
  for_each = var.CNAME
  zone     = var.zone
  name     = each.value.name
  cname    = each.value.value
}

resource "regru_dns_txt_record" "TXT_record" {
  for_each = var.TXT
  zone     = var.zone
  name     = each.value.name
  records  = each.value.values
}

resource "regru_dns_mx_record" "MX_record" {
  for_each = var.MX
  zone     = var.zone
  name     = each.value.name

  dynamic "record" {
    for_each = each.value.records
    content {
      priority = record.value.priority
      servers  = record.value.servers
    }
  }
}

resource "regru_dns_ns_record" "NS_record" {
  for_each = var.NS
  zone     = var.zone
  name     = each.value.name

  dynamic "record" {
    for_each = each.value.records
    content {
      priority = record.value.priority
      servers  = record.value.servers
    }
  }
}

resource "regru_dns_caa_record" "CAA_record" {
  for_each = var.CAA
  zone     = var.zone
  name     = each.value.name

  dynamic "record" {
    for_each = each.value.records
    content {
      flag  = record.value.flag
      tag   = record.value.tag
      value = record.value.value
    }
  }
}

resource "regru_dns_srv_record" "SRV_record" {
  for_each = var.SRV
  zone     = var.zone
  name     = each.value.name

  dynamic "record" {
    for_each = each.value.records
    content {
      priority = record.value.priority
      weight   = record.value.weight
      port     = record.value.port
      targets  = record.value.targets
    }
  }
}
