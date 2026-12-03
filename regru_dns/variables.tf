variable "zone" {
  type = string
}

# One entry per record name: all values of that name live in one resource.
# reg.ru has no per-record TTL. Hostnames are written without the trailing dot.

variable "A" {
  type = map(object({
    name   = string
    values = list(string)
  }))

  default = {}
}

variable "AAAA" {
  type = map(object({
    name   = string
    values = list(string)
  }))

  default = {}
}

# name cannot be "@".
variable "CNAME" {
  type = map(object({
    name  = string
    value = string
  }))

  default = {}
}

variable "TXT" {
  type = map(object({
    name   = string
    values = list(string)
  }))

  default = {}
}

variable "MX" {
  type = map(object({
    name = string
    records = list(object({
      priority = number
      servers  = list(string)
    }))
  }))

  default = {}
}

# name cannot be "@": apex NS are managed by the registrar.
variable "NS" {
  type = map(object({
    name = string
    records = list(object({
      priority = number
      servers  = list(string)
    }))
  }))

  default = {}
}

variable "CAA" {
  type = map(object({
    name = string
    records = list(object({
      flag  = optional(number, 0)
      tag   = string
      value = string
    }))
  }))

  default = {}
}

# name is "_service._protocol".
variable "SRV" {
  type = map(object({
    name = string
    records = list(object({
      priority = number
      weight   = number
      port     = number
      targets  = list(string)
    }))
  }))

  default = {}
}
