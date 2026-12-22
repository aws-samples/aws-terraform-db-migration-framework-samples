variable "tags" {
  description = "Tags to be attached to the KMS Key"
  type        = map(any)
}

variable "codepipeline_role_arn" {
  description = "ARN of the codepipeline IAM role"
  type        = string
}

variable "key_admin_principal_arns" {
  description = "Optional ARNs of IAM roles or users that administer the key (no data-plane access). By default, key administration is delegated to IAM policies in this account."
  type        = list(string)
  default     = []
}
