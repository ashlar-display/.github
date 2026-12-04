variable "name" {
  description = "Repository name."
  type        = string
}

variable "description" {
  description = "Repository description."
  type        = string
}

variable "homepage" {
  description = "Repository homepage URL."
  type        = string
  default     = "https://ashlar-display.org"
  nullable    = false
}

variable "topics" {
  description = "Repository topics."
  type        = list(string)
}

variable "sha_pinning_required" {
  description = "Whether actions and reusable workflows must be pinned to a full-length commit SHA."
  type        = bool
  default     = true
  nullable    = false
}
