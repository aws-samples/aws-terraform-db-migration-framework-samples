variable "env" {
  type = string
}

variable "port" {
  type = string
}

variable "vpc_id" {
  type = string
}


variable "db_name" {
  type = string
}



#Security Group 

#Variable for sg
variable "sg_ports" {
  type = list(any)
}

variable "cidr_blocks" {
  type = list(any)
}



#Subnet_IDs
variable "subnet_ids" {
  type = list(any)
}




#Region
variable "region" {
  type = string
}

#Project-Code
variable "project_code" {
  type = string
}

variable "protocol" {
  type    = string
  default = "TCP"
}

#Client-Name
variable "client" {
  type = string
}

#Parameter group
variable "parameter_group_name" {
  type = string
}

variable "master_username" {
  description = "Master user name of the DB instance. RDS generates the password and stores it in Secrets Manager."
  type        = string
  default     = "dbadmin"
}

variable "kms_key_alias" {
  description = "Alias name (without the alias/ prefix) of the customer managed KMS key created by setup/db-ssm-params"
  type        = string
  default     = "aws-encryption-key"
}

variable "ssm_prefix" {
  description = "Parameter Store path prefix of the project parameters"
  type        = string
  default     = "/demo/dbdevops"
}

variable "deletion_protection" {
  description = "Whether deletion protection is turned on for the DB instance. Set to false before you delete the instance."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Whether to skip the final DB snapshot when the instance is deleted"
  type        = bool
  default     = true
}

#RDS_Name
variable "name" {
  type = string
}

variable "allocated_storage" {
  type = string
}
variable "max_allocated_storage" {
  type = string
}
variable "engine" {
  type = string
}
variable "engine_version" {
  type = string
}
variable "instance_class" {
  type = string
}
variable "identifier" {
  type = string
}
variable "family" {
  type = string
}

variable "backup_retention_period" {
  type = string
}
variable "transit" {
  type = string
}

variable "multi_az" {
  description = "Whether the DB instance is Multi-AZ. Set to false only for dev and test environments."
  type        = bool
  default     = true
}

variable "monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds (1, 5, 10, 15, 30, or 60)"
  type        = number
  default     = 60
}

variable "monitoring_role_name" {
  description = "Name of the Enhanced Monitoring IAM role created by setup/db-ssm-params"
  type        = string
  default     = "dbdevops-rds-monitoring-role"
}
