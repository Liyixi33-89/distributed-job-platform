-- ============================================================
-- DJMP  重试死信与补偿（DB-07）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- retry_policy  重试策略表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `retry_policy` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `policy_code` VARCHAR(64) NOT NULL COMMENT '策略编码',
  `policy_name` VARCHAR(128) NOT NULL COMMENT '策略名称',
  `policy_type` VARCHAR(32) NOT NULL COMMENT '策略适用类型',
  `retry_mode` VARCHAR(32) NOT NULL COMMENT '重试模式',
  `max_retry_count` INT NOT NULL COMMENT '最大重试次数（不含首次）',
  `initial_interval_ms` BIGINT NOT NULL COMMENT '初始重试间隔',
  `max_interval_ms` BIGINT NOT NULL COMMENT '最大重试间隔',
  `multiplier` DECIMAL(8,3) NOT NULL COMMENT '指数退避倍率',
  `jitter_mode` VARCHAR(32) NOT NULL COMMENT '抖动模式',
  `jitter_factor` DECIMAL(5,4) NULL COMMENT '抖动系数',
  `max_retry_duration_seconds` BIGINT NULL COMMENT '最大重试时间窗口',
  `retry_deadline_seconds` BIGINT NULL COMMENT '相对截止时间',
  `retryable_error_codes` JSON NULL COMMENT '可重试错误编码',
  `non_retryable_error_codes` JSON NULL COMMENT '不可重试错误编码',
  `enabled` TINYINT NOT NULL COMMENT '是否启用',
  `version` INT NOT NULL COMMENT '策略版本',
  `description` VARCHAR(512) NULL COMMENT '策略说明',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_policy_code_version_deleted_at` (`policy_code`, `version`, `deleted_at`),
  KEY `idx_policy_type_enabled` (`policy_type`, `enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='重试策略表';

-- ---------------------------------------------------------------
-- exe_retry_record  任务执行重试记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_retry_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `retry_no` VARCHAR(64) NOT NULL COMMENT '重试记录业务编号',
  `execution_id` BIGINT NOT NULL COMMENT '关联 Execution',
  `source_attempt_id` BIGINT NOT NULL COMMENT '触发本次重试的失败 Attempt',
  `target_attempt_id` BIGINT NULL COMMENT '实际创建的目标 Attempt',
  `retry_policy_id` BIGINT NULL COMMENT '重试策略 ID',
  `retry_policy_version` INT NULL COMMENT '策略版本',
  `retry_config_snapshot` JSON NOT NULL COMMENT '策略快照',
  `retry_sequence` INT NOT NULL COMMENT '重试序号',
  `retry_status` VARCHAR(32) NOT NULL COMMENT '重试状态',
  `failure_code` VARCHAR(128) NULL COMMENT '失败错误编码',
  `failure_message` VARCHAR(1024) NULL COMMENT '失败摘要',
  `next_retry_at` DATETIME(3) NULL COMMENT '计划重试时间',
  `retry_deadline_at` DATETIME(3) NULL COMMENT '最晚重试时间',
  `claimed_by` VARCHAR(128) NULL COMMENT '领取实例',
  `claimed_at` DATETIME(3) NULL COMMENT '领取时间',
  `lease_until` DATETIME(3) NULL COMMENT '租约到期时间',
  `lease_version` BIGINT NOT NULL COMMENT '租约版本（fencing token）',
  `actual_retry_at` DATETIME(3) NULL COMMENT '实际重试时间',
  `completed_at` DATETIME(3) NULL COMMENT '重试安排结束时间',
  `terminal_reason` VARCHAR(64) NULL COMMENT '终止原因',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exe_retry_retry_no` (`retry_no`),
  UNIQUE KEY `uk_execution_id_source_attempt_id_retry_sequence` (`execution_id`, `source_attempt_id`, `retry_sequence`),
  KEY `idx_exe_retry_retry_status_next_retry_at` (`retry_status`, `next_retry_at`),
  KEY `idx_exe_retry_lease_until` (`lease_until`),
  KEY `idx_execution_id_created_at` (`execution_id`, `created_at`),
  KEY `idx_exe_retry_policy` (`retry_policy_id`),
  KEY `idx_exe_retry_target_attempt` (`target_attempt_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='任务执行重试记录表';

-- ---------------------------------------------------------------
-- msg_retry_record  消息消费重试记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_retry_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `retry_no` VARCHAR(64) NOT NULL COMMENT '重试编号',
  `message_id` VARCHAR(128) NOT NULL COMMENT '原始消息 ID',
  `consumer_group_id` BIGINT NOT NULL COMMENT '消费组 ID',
  `consume_record_id` BIGINT NOT NULL COMMENT '消费记录 ID',
  `source_retry_id` BIGINT NULL COMMENT '上一次重试记录 ID',
  `retry_policy_id` BIGINT NULL COMMENT '重试策略 ID',
  `retry_policy_version` INT NULL COMMENT '策略版本',
  `retry_config_snapshot` JSON NOT NULL COMMENT '策略快照',
  `retry_sequence` INT NOT NULL COMMENT '重试序号',
  `retry_status` VARCHAR(32) NOT NULL COMMENT '重试状态',
  `failure_code` VARCHAR(128) NULL COMMENT '失败编码',
  `failure_message` VARCHAR(1024) NULL COMMENT '失败摘要',
  `next_retry_at` DATETIME(3) NULL COMMENT '下一次重试时间',
  `retry_deadline_at` DATETIME(3) NULL COMMENT '重试截止时间',
  `claimed_by` VARCHAR(128) NULL COMMENT '领取实例',
  `claimed_at` DATETIME(3) NULL COMMENT '领取时间',
  `lease_until` DATETIME(3) NULL COMMENT '租约到期时间',
  `lease_version` BIGINT NOT NULL COMMENT '租约版本',
  `broker_type` VARCHAR(32) NULL COMMENT 'Broker 类型',
  `physical_topic` VARCHAR(255) NULL COMMENT '物理 Topic',
  `broker_partition` VARCHAR(128) NULL COMMENT '分区标识',
  `broker_offset` VARCHAR(128) NULL COMMENT '原始消息 Offset',
  `retry_message_reference` VARCHAR(512) NULL COMMENT '重试消息引用',
  `actual_retry_at` DATETIME(3) NULL COMMENT '实际重试时间',
  `completed_at` DATETIME(3) NULL COMMENT '完成时间',
  `terminal_reason` VARCHAR(64) NULL COMMENT '终止原因',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_retry_retry_no` (`retry_no`),
  UNIQUE KEY `uk_consumer_group_id_message_id_retry_sequence` (`consumer_group_id`, `message_id`, `retry_sequence`),
  KEY `idx_msg_retry_retry_status_next_retry_at` (`retry_status`, `next_retry_at`),
  KEY `idx_msg_retry_lease_until` (`lease_until`),
  KEY `idx_msg_retry_consumer_group_id_created_at` (`consumer_group_id`, `created_at`),
  KEY `idx_msg_retry_consume_record` (`consume_record_id`),
  KEY `idx_msg_retry_policy` (`retry_policy_id`),
  KEY `idx_msg_retry_source` (`source_retry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息消费重试记录表';

-- ---------------------------------------------------------------
-- msg_dead_letter  消息死信记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_dead_letter` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `dead_letter_no` VARCHAR(64) NOT NULL COMMENT '死信编号',
  `message_id` VARCHAR(128) NOT NULL COMMENT '原始消息 ID',
  `consumer_group_id` BIGINT NOT NULL COMMENT '消费组 ID',
  `consume_record_id` BIGINT NOT NULL COMMENT '消费记录 ID',
  `last_retry_id` BIGINT NULL COMMENT '最后一次重试记录 ID',
  `dead_letter_reason` VARCHAR(64) NOT NULL COMMENT '死信原因',
  `failure_code` VARCHAR(128) NULL COMMENT '最终失败编码',
  `failure_message` VARCHAR(1024) NULL COMMENT '最终失败摘要',
  `payload_reference` VARCHAR(512) NULL COMMENT '原始消息载荷引用',
  `payload_snapshot` JSON NULL COMMENT '必要的消息摘要快照',
  `original_topic` VARCHAR(255) NULL COMMENT '原始物理 Topic',
  `original_partition` VARCHAR(128) NULL COMMENT '原始分区',
  `original_offset` VARCHAR(128) NULL COMMENT '原始 Offset',
  `retry_count` INT NOT NULL COMMENT '已重试次数',
  `dead_letter_status` VARCHAR(32) NOT NULL COMMENT '死信状态',
  `replay_count` INT NOT NULL COMMENT '已重放次数',
  `last_replay_at` DATETIME(3) NULL COMMENT '最近重放时间',
  `last_replay_by` BIGINT NULL COMMENT '最近操作人',
  `resolved_at` DATETIME(3) NULL COMMENT '解决时间',
  `resolved_by` BIGINT NULL COMMENT '解决人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dead_letter_no` (`dead_letter_no`),
  UNIQUE KEY `uk_consumer_group_id_message_id` (`consumer_group_id`, `message_id`),
  KEY `idx_dead_letter_status_created_at` (`dead_letter_status`, `created_at`),
  KEY `idx_dead_letter_consumer_group_id_created_at` (`consumer_group_id`, `created_at`),
  KEY `idx_dead_letter_reason_created_at` (`dead_letter_reason`, `created_at`),
  KEY `idx_dead_letter_consume_record` (`consume_record_id`),
  KEY `idx_dead_letter_last_retry` (`last_retry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息死信记录表';

-- ---------------------------------------------------------------
-- cmp_compensation_record  业务补偿记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `cmp_compensation_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `compensation_no` VARCHAR(64) NOT NULL COMMENT '补偿编号',
  `compensation_type` VARCHAR(32) NOT NULL COMMENT '补偿类型',
  `source_type` VARCHAR(32) NOT NULL COMMENT '来源类型',
  `source_id` VARCHAR(128) NOT NULL COMMENT '来源业务对象 ID',
  `execution_id` BIGINT NULL COMMENT '关联 Execution',
  `source_message_id` VARCHAR(128) NULL COMMENT '来源消息 ID',
  `application_id` BIGINT NOT NULL COMMENT '所属应用',
  `handler_code` VARCHAR(128) NOT NULL COMMENT '处理器编码（注册标识，非 Java 类名）',
  `handler_version` VARCHAR(64) NOT NULL COMMENT '处理器版本',
  `handler_config_snapshot` JSON NULL COMMENT '处理器配置快照',
  `idempotency_key` VARCHAR(128) NOT NULL COMMENT '补偿幂等键',
  `compensation_status` VARCHAR(32) NOT NULL COMMENT '补偿状态',
  `trigger_mode` VARCHAR(32) NOT NULL COMMENT '触发方式',
  `trigger_reason` VARCHAR(1024) NULL COMMENT '补偿触发原因',
  `request_reference` VARCHAR(512) NULL COMMENT '补偿请求数据引用',
  `request_snapshot` JSON NULL COMMENT '补偿请求快照',
  `retry_policy_id` BIGINT NULL COMMENT '补偿重试策略',
  `retry_policy_version` INT NULL COMMENT '策略版本',
  `max_retry_count` INT NOT NULL COMMENT '最大补偿重试次数',
  `retry_count` INT NOT NULL COMMENT '已执行补偿重试次数',
  `next_retry_at` DATETIME(3) NULL COMMENT '下一次补偿时间',
  `started_at` DATETIME(3) NULL COMMENT '开始时间',
  `completed_at` DATETIME(3) NULL COMMENT '完成时间',
  `failure_code` VARCHAR(128) NULL COMMENT '失败编码',
  `failure_message` VARCHAR(1024) NULL COMMENT '失败摘要',
  `result_status` VARCHAR(32) NULL COMMENT '结果确认状态（SUCCESS/RETRYABLE_FAILURE/NON_RETRYABLE_FAILURE/UNKNOWN）',
  `created_by` BIGINT NULL COMMENT '创建人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_compensation_no` (`compensation_no`),
  UNIQUE KEY `uk_application_id_idempotency_key` (`application_id`, `idempotency_key`),
  KEY `idx_compensation_status_next_retry_at` (`compensation_status`, `next_retry_at`),
  KEY `idx_source_type_source_id` (`source_type`, `source_id`),
  KEY `idx_execution_id` (`execution_id`),
  KEY `idx_cmp_record_created_at` (`created_at`),
  KEY `idx_cmp_retry_policy` (`retry_policy_id`),
  KEY `idx_cmp_source_message` (`source_message_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='业务补偿记录表';

-- ---------------------------------------------------------------
-- cmp_compensation_attempt  补偿执行尝试表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `cmp_compensation_attempt` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `compensation_id` BIGINT NOT NULL COMMENT '补偿记录 ID',
  `attempt_no` INT NOT NULL COMMENT '补偿尝试序号',
  `execution_id` BIGINT NULL COMMENT '执行域关联 ID',
  `execution_attempt_id` BIGINT NULL COMMENT '执行域 Attempt ID',
  `attempt_status` VARCHAR(32) NOT NULL COMMENT '尝试状态',
  `worker_instance_id` VARCHAR(128) NULL COMMENT '执行实例',
  `request_reference` VARCHAR(512) NULL COMMENT '请求数据引用',
  `response_reference` VARCHAR(512) NULL COMMENT '响应数据引用',
  `started_at` DATETIME(3) NULL COMMENT '开始时间',
  `completed_at` DATETIME(3) NULL COMMENT '完成时间',
  `duration_ms` BIGINT NULL COMMENT '执行耗时',
  `failure_code` VARCHAR(128) NULL COMMENT '失败编码',
  `failure_message` VARCHAR(1024) NULL COMMENT '失败摘要',
  `lease_version` BIGINT NOT NULL COMMENT '执行租约版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_compensation_id_attempt_no` (`compensation_id`, `attempt_no`),
  KEY `idx_cmp_attempt_compensation_id_created_at` (`compensation_id`, `created_at`),
  KEY `idx_attempt_status_created_at` (`attempt_status`, `created_at`),
  KEY `idx_cmp_attempt_execution` (`execution_id`),
  KEY `idx_cmp_attempt_exec_attempt` (`execution_attempt_id`),
  KEY `idx_cmp_attempt_worker` (`worker_instance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='补偿执行尝试表';

-- ---------------------------------------------------------------
-- cmp_compensation_event  补偿事件表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `cmp_compensation_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `compensation_id` BIGINT NOT NULL COMMENT '补偿记录 ID',
  `event_id` VARCHAR(64) NOT NULL COMMENT '事件唯一编号',
  `event_type` VARCHAR(64) NOT NULL COMMENT '事件类型',
  `old_status` VARCHAR(32) NULL COMMENT '旧状态',
  `new_status` VARCHAR(32) NULL COMMENT '新状态',
  `event_source` VARCHAR(32) NOT NULL COMMENT '事件来源',
  `event_payload` JSON NULL COMMENT '事件数据',
  `operator_id` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_cmp_event_event_id` (`event_id`),
  KEY `idx_cmp_event_compensation_id_created_at` (`compensation_id`, `created_at`),
  KEY `idx_event_type_created_at` (`event_type`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='补偿事件表';

-- ---------------------------------------------------------------
-- retry_operation_record  重试操作记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `retry_operation_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `operation_no` VARCHAR(64) NOT NULL COMMENT '操作编号',
  `retry_domain` VARCHAR(32) NOT NULL COMMENT '重试所属领域',
  `retry_record_id` BIGINT NOT NULL COMMENT '重试记录 ID',
  `retry_no` VARCHAR(64) NULL COMMENT '重试业务编号',
  `operation_type` VARCHAR(32) NOT NULL COMMENT '操作类型',
  `operation_status` VARCHAR(32) NOT NULL COMMENT '操作结果',
  `before_snapshot` JSON NULL COMMENT '操作前状态',
  `after_snapshot` JSON NULL COMMENT '操作后状态',
  `operation_reason` VARCHAR(1024) NULL COMMENT '操作原因',
  `operator_id` BIGINT NOT NULL COMMENT '操作人',
  `request_id` VARCHAR(64) NULL COMMENT '请求追踪 ID',
  `batch_id` VARCHAR(64) NULL COMMENT '批次标识（批量操作）',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_retry_op_operation_no` (`operation_no`),
  KEY `idx_retry_domain_retry_record_id_created_at` (`retry_domain`, `retry_record_id`, `created_at`),
  KEY `idx_retry_op_operator_id_created_at` (`operator_id`, `created_at`),
  KEY `idx_retry_op_batch_id` (`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='重试操作记录表';

-- ---------------------------------------------------------------
-- dead_letter_operation_record  死信操作记录表   [DB-07]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `dead_letter_operation_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `operation_no` VARCHAR(64) NOT NULL COMMENT '操作编号',
  `dead_letter_id` BIGINT NOT NULL COMMENT '死信记录 ID',
  `operation_type` VARCHAR(32) NOT NULL COMMENT '操作类型',
  `operation_status` VARCHAR(32) NOT NULL COMMENT '操作结果',
  `replay_request_id` VARCHAR(64) NULL COMMENT '重放请求编号',
  `batch_id` VARCHAR(64) NULL COMMENT '批次标识（批量操作）',
  `before_snapshot` JSON NULL COMMENT '操作前快照',
  `after_snapshot` JSON NULL COMMENT '操作后快照',
  `operation_reason` VARCHAR(1024) NULL COMMENT '操作原因',
  `operator_id` BIGINT NOT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dead_letter_op_operation_no` (`operation_no`),
  KEY `idx_dead_letter_id_created_at` (`dead_letter_id`, `created_at`),
  KEY `idx_dead_letter_op_operator_id_created_at` (`operator_id`, `created_at`),
  KEY `idx_dead_letter_op_batch_id` (`batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='死信操作记录表';
