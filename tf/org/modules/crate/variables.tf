variable "name" {
  description = "Repository name, the same as the crate's."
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

variable "required_checks" {
  description = "Status checks required on develop (the \"Develop CI\" ruleset)."
  type        = list(string)
  default     = ["Test", "MSRV", "Coverage"]
  nullable    = false
}

variable "require_signed_commits" {
  description = "Whether main and develop require signed commits. Off until the release workflows commit through the API (stack board: Shared release workflows)."
  type        = bool
  default     = false
  nullable    = false
}

variable "release_reviewer" {
  description = "GitHub user ID of the required reviewer for the release environment."
  type        = number
}
