# VPC Configuration
variable "vpc_id" {
  description = "The VPC ID where DMS replication instance will be deployed"
  type        = string
}

# Security Group Configuration
variable "database_port" {
  description = "Database port for DMS security group rules (default: 3306 for MySQL)"
  type        = number
  default     = 3306
}

variable "ingress_cidr_blocks" {
  description = "List of CIDR blocks allowed to access DMS replication instance"
  type        = list(string)
  default     = []
}

variable "source_vpc_cidr_blocks" {
  description = "List of source VPC CIDR blocks that DMS needs to communicate with"
  type        = list(string)
  default     = []
}

variable "target_vpc_cidr_blocks" {
  description = "List of target VPC CIDR blocks that DMS needs to communicate with"
  type        = list(string)
  default     = []
}

# DMS Replication Instance Configuration
variable "replication_instance_engine_version" {
  description = "The engine version number of the replication instance"
  type        = string
  default     = "3.5"
}

variable "replication_instance_class" {
  description = "The compute and memory capacity of the replication instance"
  type        = string
  default     = "dms.t3.medium"
}

variable "replication_instance_storage" {
  description = "The amount of storage (in gigabytes) to be initially allocated for the replication instance"
  type        = number
  default     = 100
}

variable "apply_immediately" {
  description = "Indicates whether the changes should be applied immediately or during the next maintenance window"
  type        = bool
  default     = false
}

variable "auto_minor_version_upgrade" {
  description = "Indicates that minor engine upgrades will be applied automatically to the replication instance during the maintenance window"
  type        = bool
  default     = false
}

variable "allow_major_version_upgrade" {
  description = "Indicates that major version upgrades are allowed"
  type        = bool
  default     = false
}

variable "multi_az" {
  description = "Specifies if the replication instance is a multi-AZ deployment"
  type        = bool
  default     = false
}

variable "preferred_maintenance_window" {
  description = "The weekly time range during which system maintenance can occur, in Universal Coordinated Time (UTC)"
  type        = string
  default     = "sun:10:30-sun:14:30"
}

variable "replication_instance_subnet_ids" {
  description = "A list of VPC subnet IDs to use for the replication instance"
  type        = list(string)
  default     = []
}

# Source Endpoint Configuration
variable "create_source_endpoint" {
  description = "Whether to create a source endpoint"
  type        = bool
  default     = false
}

variable "source_engine_name" {
  description = "The type of engine for the endpoint (e.g., mysql, postgres, aurora-postgresql)"
  type        = string
  default     = "mysql"
}

variable "source_server_name" {
  description = "The host name of the source database server"
  type        = string
  default     = ""
}

variable "source_database_name" {
  description = "The name of the source database"
  type        = string
  default     = ""
}

variable "source_port" {
  description = "The port used by the source database"
  type        = number
  default     = 3306
}

variable "source_username" {
  description = "The user name to be used to login to the source database"
  type        = string
  default     = ""
}

variable "source_password" {
  description = "The password to be used to login to the source database"
  type        = string
  default     = ""
  sensitive   = true
}

variable "source_extra_connection_attributes" {
  description = "Additional attributes associated with the connection"
  type        = string
  default     = ""
}

variable "source_secrets_manager_access_role_arn" {
  description = "The ARN of the IAM role that AWS DMS can assume to retrieve secrets from AWS Secrets Manager"
  type        = string
  default     = null
}

variable "source_secrets_manager_arn" {
  description = "The full ARN of the Secrets Manager secret that contains the source endpoint connection details"
  type        = string
  default     = null
}

variable "source_ssl_mode" {
  description = "The SSL mode to use for the connection"
  type        = string
  default     = "none"
}

# Target Endpoint Configuration
# Database Target Configuration
variable "create_target_endpoint" {
  description = "Whether to create a target endpoint"
  type        = bool
  default     = false
}

variable "target_engine_name" {
  description = "The type of engine for the endpoint (e.g., mysql, postgres, aurora-postgresql, s3)"
  type        = string
  default     = "mysql"
}

variable "target_extra_connection_attributes" {
  description = "Additional attributes associated with the connection"
  type        = string
  default     = ""

}


variable "target_server_name" {
  description = "The host name of the target database server"
  type        = string
  default     = ""
}

variable "target_database_name" {
  description = "The name of the target database"
  type        = string
  default     = ""
}

variable "target_port" {
  description = "The port used by the target database"
  type        = number
  default     = null
}

variable "target_username" {
  description = "The user name to be used to login to the target database"
  type        = string
  default     = ""
  sensitive   = true
}

variable "target_password" {
  description = "The password to be used to login to the target database"
  type        = string
  default     = ""
  sensitive   = true
}

variable "target_ssl_mode" {
  description = "The SSL mode to use for the connection"
  type        = string
  default     = "none"
}

variable "target_secrets_manager_access_role_arn" {
  description = "The ARN of the IAM role that AWS DMS can assume to retrieve secrets from AWS Secrets Manager"
  type        = string
  default     = null
}

variable "target_secrets_manager_arn" {
  description = "The full ARN of the Secrets Manager secret that contains the target endpoint connection details"
  type        = string
  default     = null
}

# S3 Target Configuration
variable "s3_bucket_name" {
  description = "The name of the S3 bucket to use as target"
  type        = string
  default     = ""
}

variable "s3_bucket_folder" {
  description = "An optional folder (prefix) in the S3 bucket"
  type        = string
  default     = null
}

variable "s3_cdc_inserts_only" {
  description = "Only write insert operations to .csv output files"
  type        = bool
  default     = false
}

variable "s3_csv_row_delimiter" {
  description = "The delimiter used to separate rows in the .csv output files"
  type        = string
  default     = "\\n"
}

variable "s3_csv_delimiter" {
  description = "The delimiter used to separate columns in the .csv output files"
  type        = string
  default     = ","
}

variable "s3_data_format" {
  description = "The format of the data that will be written to the S3 bucket"
  type        = string
  default     = "csv"
}

variable "s3_compression_type" {
  description = "An optional parameter to use GZIP to compress the target files"
  type        = string
  default     = "NONE"
}

variable "s3_date_partition_delimiter" {
  description = "Specifies the date partitioning delimiter"
  type        = string
  default     = "NONE"
}

variable "s3_date_partition_enabled" {
  description = "Enables date partitioning for the S3 target endpoint"
  type        = bool
  default     = false
}

variable "s3_date_partition_sequence" {
  description = "Specifies the date partitioning sequence"
  type        = string
  default     = "YYYYMMDD"
}

variable "s3_include_op_for_full_load" {
  description = "Includes the operation type for full load"
  type        = bool
  default     = false
}

variable "s3_parquet_timestamp_in_millisecond" {
  description = "Specifies whether to write timestamp columns in milliseconds"
  type        = bool
  default     = false
}

variable "s3_timestamp_column_name" {
  description = "Specifies the column to add as the timestamp column"
  type        = string
  default     = null
}

variable "s3_service_access_role_arn" {
  description = "The ARN of the IAM role that allows DMS to access the S3 bucket"
  type        = string
  default     = ""
}

# Replication Task Configuration
variable "create_replication_task" {
  description = "Whether to create a replication task"
  type        = bool
  default     = false
}

variable "start_replication_task" {
  description = "Whether to start the replication task immediately"
  type        = bool
  default     = false
}

variable "migration_type" {
  description = "The migration type (full-load, cdc, full-load-and-cdc)"
  type        = string
  default     = "full-load-and-cdc"
}

variable "existing_source_endpoint_arn" {
  description = "ARN of an existing source endpoint (if not creating one)"
  type        = string
  default     = ""
}

variable "existing_target_endpoint_arn" {
  description = "ARN of an existing target endpoint (if not creating one)"
  type        = string
  default     = ""
}

variable "replication_task_settings" {
  description = "JSON string of replication task settings (optional, uses file if not provided)"
  type        = string
  default     = null
}

variable "table_mappings" {
  description = "JSON string of table mappings (optional, uses file if not provided)"
  type        = string
  default     = null
}