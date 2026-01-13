# # main.tf
# terraform {
#   required_version = ">= 1.0"
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = ">= 5.0"
#     }
#   }
# }

# Create context for labeling (naming conventions)
module "this" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace   = "test" #var.namespace
  environment = "test" #var.environment
  stage       = "test" #var.stage
  name        = "test" #var.name
  delimiter   = "test" #var.delimiter

}
# 1. DMS IAM Roles (Required for DMS to work)
module "dms_iam" {
  source  = "cloudposse/dms/aws//modules/dms-iam"
  version = "2.0.0" # Pin to specific version in production

  context = module.this.context
}

# Security Group for DMS
resource "aws_security_group" "dms_replication_security_group" {
  name        = "${module.this.name}-dms-replication-sg"
  description = "Security group for DMS replication instance"
  vpc_id      = var.vpc_id
  tags        = module.this.tags
}

# Ingress rule - allow from vpcs or on-premises networks
resource "aws_security_group_rule" "dms_ingress_from_app" {
  description       = "Allow access from any vpc or on-premises network to DMS replication instance"
  type              = "ingress"
  from_port         = var.database_port
  to_port           = var.database_port
  protocol          = "tcp"
  cidr_blocks       = var.ingress_cidr_blocks
  security_group_id = aws_security_group.dms_replication_security_group.id
}

# Egress rule to source VPC(s)
resource "aws_security_group_rule" "dms_egress_to_source_vpcs" {
  description       = "Allow outbound traffic to source VPC(s)"
  type              = "egress"
  from_port         = var.database_port
  to_port           = var.database_port
  protocol          = "tcp"
  cidr_blocks       = var.source_vpc_cidr_blocks
  security_group_id = aws_security_group.dms_replication_security_group.id
}

# Egress rule to target VPC(s) - separate rule if different CIDR blocks
resource "aws_security_group_rule" "dms_egress_to_target_vpcs" {
  count = length(var.target_vpc_cidr_blocks) > 0 ? 1 : 0

  description       = "Allow outbound traffic to target VPC(s)"
  type              = "egress"
  from_port         = var.database_port
  to_port           = var.database_port
  protocol          = "tcp"
  cidr_blocks       = var.target_vpc_cidr_blocks
  security_group_id = aws_security_group.dms_replication_security_group.id
}

# 2. DMS Replication Instance
module "dms_replication_instance" {
  source  = "cloudposse/dms/aws//modules/dms-replication-instance"
  version = "2.0.0" # Pin to specific version in production

  engine_version               = var.replication_instance_engine_version
  replication_instance_class   = var.replication_instance_class
  allocated_storage            = var.replication_instance_storage
  apply_immediately            = var.apply_immediately
  auto_minor_version_upgrade   = var.auto_minor_version_upgrade
  allow_major_version_upgrade  = var.allow_major_version_upgrade
  multi_az                     = var.multi_az
  publicly_accessible          = false # Typically false for security
  preferred_maintenance_window = var.preferred_maintenance_window
  vpc_security_group_ids       = [aws_security_group.dms_replication_security_group.id]
  subnet_ids                   = var.replication_instance_subnet_ids

  context = module.this.context

  depends_on = [
    # The required DMS roles must be present before replication instances can be provisioned
    module.dms_iam,
  ]
}

# 3. DMS Source Endpoint
module "dms_source_endpoint" {
  source  = "cloudposse/dms/aws//modules/dms-endpoint"
  version = "2.0.0" # Pin to specific version in production

  count = var.create_source_endpoint ? 1 : 0

  endpoint_type                   = "source"
  engine_name                     = var.source_engine_name
  server_name                     = var.source_server_name
  database_name                   = var.source_database_name
  port                            = var.source_port
  username                        = var.source_username
  password                        = var.source_password
  extra_connection_attributes     = var.source_extra_connection_attributes
  secrets_manager_access_role_arn = var.source_secrets_manager_access_role_arn
  secrets_manager_arn             = var.source_secrets_manager_arn
  ssl_mode                        = var.source_ssl_mode

  attributes = ["source"]
  context    = module.this.context
}

# 4.1. DMS Target Endpoint (Example: RDS optionally for S3)
module "dms_target_endpoint_database" {
  source  = "cloudposse/dms/aws//modules/dms-endpoint"
  version = "2.0.0"

  count = var.create_target_endpoint && var.target_engine_name != "s3" ? 1 : 0

  endpoint_type                   = "target"
  engine_name                     = var.target_engine_name
  server_name                     = var.target_server_name
  database_name                   = var.target_database_name
  port                            = var.target_port
  username                        = var.target_username
  password                        = var.target_password
  extra_connection_attributes     = var.target_extra_connection_attributes
  secrets_manager_access_role_arn = var.target_secrets_manager_access_role_arn
  secrets_manager_arn             = var.target_secrets_manager_arn
  ssl_mode                        = var.target_ssl_mode

  attributes = ["target", "database"]
  context    = module.this.context
}

# 4.2.  S3 Target Endpoint
module "dms_target_endpoint_s3" {
  source  = "cloudposse/dms/aws//modules/dms-endpoint"
  version = "2.0.0"

  count = var.create_target_endpoint && var.target_engine_name == "s3" ? 1 : 0

  endpoint_type = "target"
  engine_name   = "s3"

  s3_settings = {
    bucket_name                      = var.s3_bucket_name
    bucket_folder                    = var.s3_bucket_folder
    cdc_inserts_only                 = var.s3_cdc_inserts_only
    csv_row_delimiter                = var.s3_csv_row_delimiter
    csv_delimiter                    = var.s3_csv_delimiter
    data_format                      = var.s3_data_format
    compression_type                 = var.s3_compression_type
    date_partition_delimiter         = var.s3_date_partition_delimiter
    date_partition_enabled           = var.s3_date_partition_enabled
    date_partition_sequence          = var.s3_date_partition_sequence
    include_op_for_full_load         = var.s3_include_op_for_full_load
    parquet_timestamp_in_millisecond = var.s3_parquet_timestamp_in_millisecond
    timestamp_column_name            = var.s3_timestamp_column_name
    service_access_role_arn          = var.s3_service_access_role_arn
  }

  extra_connection_attributes = var.target_extra_connection_attributes

  attributes = ["target", "s3"]
  context    = module.this.context
}

# 5. DMS Replication Task
module "dms_replication_task" {
  source  = "cloudposse/dms/aws//modules/dms-replication-task"
  version = "2.0.0"

  count = var.create_replication_task ? 1 : 0

  replication_instance_arn = module.dms_replication_instance.replication_instance_arn
  start_replication_task   = var.start_replication_task
  migration_type           = var.migration_type
  source_endpoint_arn      = var.create_source_endpoint ? module.dms_source_endpoint[0].endpoint_arn : var.existing_source_endpoint_arn

  # Conditional target endpoint ARN
  target_endpoint_arn = var.create_target_endpoint ? (
    var.target_engine_name == "s3" ?
    module.dms_target_endpoint_s3[0].endpoint_arn :
    module.dms_target_endpoint_database[0].endpoint_arn
  ) : var.existing_target_endpoint_arn

  replication_task_settings = file("${path.module}/config/replication-task-settings.json")
  table_mappings            = file("${path.module}/config/replication-task-table-mappings.json")

  context = module.this.context

  depends_on = [
    module.dms_source_endpoint,
    module.dms_target_endpoint_database,
    module.dms_target_endpoint_s3
  ]
}