variable "name" {
  description = "Repository name, the same as the crate's."
  type        = string
}

variable "description" {
  description = "Repository description."
  type        = string
}

variable "topics" {
  description = "Repository topics."
  type        = list(string)
}

variable "required_checks" {
  description = "Status checks required on develop (the \"Develop CI\" ruleset)."
  type        = list(string)
  default     = ["Test", "MSRV", "Coverage"]
}

variable "release_reviewer" {
  description = "GitHub user ID of the required reviewer for the release environment."
  type        = number
}
