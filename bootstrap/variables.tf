variable "region" {
  description = "AWS Region of the state bucket, as a full Region code (for example eu-central-1)."
  type        = string
}

variable "state_bucket_prefix" {
  description = "The state bucket's name before its account regional suffix (-<account ID>-<Region>-an)."
  type        = string
}

variable "maintainer_user_name" {
  description = "The maintainer's IAM user name (kept out of the repository with the other account values)."
  type        = string
}
