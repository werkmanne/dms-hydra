# terraform.tfvars

# ============ VPC Configuration ============
vpc_id = "vpc-1234567890abcdef0"

# ============ Security Group Configuration ============
database_port = 3306  # MySQL default port

# List of CIDR blocks allowed to access DMS replication instance
ingress_cidr_blocks = [
  "10.0.0.0/16",      # Main VPC
  "192.168.1.0/24",   # Management network
  "172.16.0.0/12",    # On-premises network
]

# Source VPC CIDR blocks (where source database resides)
source_vpc_cidr_blocks = [
  "10.0.0.0/16",      # Source database VPC
]

# Target VPC CIDR blocks (where target database resides)
target_vpc_cidr_blocks = [
  "10.1.0.0/16",      # Target database VPC (if different from source)
]

# ============ DMS Replication Instance Configuration ============
replication_instance_engine_version = "3.5"
replication_instance_class         = "dms.t3.medium"
replication_instance_storage       = 100
apply_immediately                  = false
auto_minor_version_upgrade         = false
allow_major_version_upgrade        = false
multi_az                           = false
preferred_maintenance_window       = "sun:10:30-sun:14:30"

# Subnets for replication instance (must be in at least 2 different AZs for best practice)
replication_instance_subnet_ids = [
  "subnet-1234567890abcdef1",
  "subnet-1234567890abcdef2",
]

# ============ Source Endpoint Configuration ============
create_source_endpoint = true

# Source database details (example: MySQL)
source_engine_name   = "mysql"
source_server_name   = "source-database.example.com"
source_database_name = "mydatabase"
source_port          = 3306
source_username      = "admin"
# source_password = "your_password_here"  # Set via environment variable or secrets manager
source_extra_connection_attributes = ""
source_ssl_mode = "require"

# Secrets Manager (optional - if using AWS Secrets Manager)
# source_secrets_manager_access_role_arn = "arn:aws:iam::123456789012:role/dms-secrets-role"
# source_secrets_manager_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:source-db-credentials-abc123"

# ============ Target Endpoint Configuration ============
create_target_endpoint = true

# Target database details (example: PostgreSQL)
target_engine_name   = "postgres"
target_server_name   = "target-database.example.com"
target_database_name = "mydatabase_target"
target_port          = 5432
target_username      = "admin"
# target_password = "your_target_password_here"  # Set via environment variable or secrets manager
target_extra_connection_attributes = ""
target_ssl_mode = "require"

# Secrets Manager for target (optional)
# target_secrets_manager_access_role_arn = "arn:aws:iam::123456789012:role/dms-target-secrets-role"
# target_secrets_manager_arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:target-db-credentials-xyz789"

# ============ S3 Target Configuration (Optional) ============
# Only use these if target_engine_name = "s3"

s3_bucket_name        = "my-dms-bucket"  # Replace with your bucket name
s3_bucket_folder      = "dms-data/"
s3_cdc_inserts_only   = false
s3_csv_row_delimiter  = "\\n"
s3_csv_delimiter      = ","
s3_data_format        = "parquet"
s3_compression_type   = "GZIP"
s3_date_partition_delimiter = "NONE"
s3_date_partition_enabled   = true
s3_date_partition_sequence  = "YYYYMMDD"
s3_include_op_for_full_load = true
s3_parquet_timestamp_in_millisecond = true
s3_timestamp_column_name    = "dms_timestamp"
s3_service_access_role_arn  = "arn:aws:iam::123456789012:role/dms-s3-access-role"

# ============ Replication Task Configuration ============
create_replication_task = true
start_replication_task  = false  # Set to true to start immediately
migration_type          = "full-load-and-cdc"

# Existing endpoint ARNs (if not creating new endpoints)
# existing_source_endpoint_arn = "arn:aws:dms:us-east-1:123456789012:endpoint:SOURCE123"
# existing_target_endpoint_arn = "arn:aws:dms:us-east-1:123456789012:endpoint:TARGET123"

# JSON configurations (optional - if not using config files)
# replication_task_settings = jsonencode({...})
# table_mappings = jsonencode({...})

# ============ Tags ============
# Example tags (if using the labeling module)
# tags = {
#   Environment = "production"
#   Project     = "data-migration"
#   Team        = "data-engineering"
#   CostCenter  = "12345"
#   ManagedBy   = "terraform"
# }