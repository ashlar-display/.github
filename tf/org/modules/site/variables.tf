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

variable "domain" {
  description = "The site's custom domain."
  type        = string
  default     = "ashlar-display.org"
  nullable    = false
}
