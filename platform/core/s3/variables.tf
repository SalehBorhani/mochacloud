variable "name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "versioning_enabled" {
  description = "Keep old versions of objects."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow deleting the bucket even if it still holds objects. Handy in a sandbox, dangerous in prod."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}
