variable "snowflake_organization" {
  description = "Snowflake organization name (first part of ORGNAME-ACCOUNTNAME)"
  type        = string
}

variable "snowflake_account" {
  description = "Snowflake account name (second part of ORGNAME-ACCOUNTNAME)"
  type        = string
}

variable "snowflake_user" {
  description = "Snowflake user Terraform logs in as"
  type        = string
}

variable "private_key_path" {
  description = "Path to the private key file for key-pair login"
  type        = string
}

variable "env" {
  description = "Environment name, used in object names (e.g. TF, DEV, PROD)"
  type        = string
  default     = "TF"
}