
variable "name" {
  description = "Nom du bucket S3"
  type        = string
}

variable "tags" {
  description = "Tags à appliquer au bucket"
  type        = map(string)
  default     = {}
}
