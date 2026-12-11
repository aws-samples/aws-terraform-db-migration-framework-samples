variable "source_repository_name" {
  type        = string
  description = "Name of the Source CodeCommit repository"
}

variable "project_name" {
  description = "Unique name for this project"
  type        = string
}

variable "codepipeline_iam_role_name" {
  description = "Name of the IAM role to be used by the project"
  type        = string
}

variable "tags" {
  description = "Tags to be attached to the IAM Role"
  type        = map(any)
}

variable "kms_key_arn" {
  description = "ARN of the KMS key that encrypts the pipeline artifacts"
  type        = string
}

variable "s3_bucket_arn" {
  description = "The ARN of the pipeline artifact S3 bucket"
  type        = string
}

variable "create_new_role" {
  type        = bool
  description = "Flag for deciding if a new role needs to be created"
  default     = true
}

variable "additional_kms_key_arns" {
  description = "ARNs of other customer managed KMS keys that the pipeline uses, for example the key that encrypts the SecureString parameters and the database secrets"
  type        = list(string)
  default     = []
}

variable "additional_s3_bucket_arns" {
  description = "ARNs of other S3 buckets that the pipeline reads and writes, for example a Terraform state bucket"
  type        = list(string)
  default     = []
}

variable "ssm_parameter_path" {
  description = "Parameter Store path (without a trailing slash) that holds the project parameters"
  type        = string
  default     = "/demo/dbdevops"
}

variable "ssm_writable_parameter_names" {
  description = "Full names of the Parameter Store parameters that the pipeline creates and updates"
  type        = list(string)
  default     = []
}

variable "secretsmanager_secret_names" {
  description = "Names of the Secrets Manager secrets that the pipeline reads. A name that ends with * is used as a name prefix."
  type        = list(string)
  default     = []
}

variable "child_pipeline_names" {
  description = "Names of the pipelines that this pipeline starts and monitors (integration pipeline only)"
  type        = list(string)
  default     = []
}

variable "rds_db_identifier" {
  description = "Identifier of the target RDS DB instance that the pipeline manages. Leave empty for pipelines that don't provision RDS."
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "ID of the VPC where the pipeline creates the DB security group. If empty, any VPC in the account and Region is allowed."
  type        = string
  default     = ""
}

variable "enable_dms" {
  description = "Whether the pipeline manages AWS DMS resources"
  type        = bool
  default     = false
}

variable "dms_subnet_group_name" {
  description = "Name of the DMS replication subnet group that the pipeline manages"
  type        = string
  default     = ""
}

variable "rds_monitoring_role_name" {
  description = "Name of the RDS Enhanced Monitoring role that the provisioning pipeline passes to RDS"
  type        = string
  default     = "dbdevops-rds-monitoring-role"
}
