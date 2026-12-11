-- ============================================================
-- DJMP  触发记录与执行实例（DB-04）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- sch_trigger_record  触发记录表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sch_trigger_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `job_id` BIGINT NOT NULL COMMENT '任务 ID',
  `schedule_id` BIGINT NULL COMMENT '调度计划 ID',
  `trigger_code` VARCHAR(64) NOT NULL COMMENT '触发唯一编码',
  `trigger_type` VARCHAR(32) NOT NULL COMMENT '触发类型',
  `trigger_source` VARCHAR(64) NULL COMMENT '触发来源',
  `scheduled_at` DATETIME(3) NULL COMMENT '计划触发时间',
  `triggered_at` DATETIME(3) NOT NULL COMMENT '实际触发时间',
  `schedule_version` INT NULL COMMENT '调度版本',
  `job_version_no` INT NOT NULL COMMENT '任务配置版本',
  `trigger_status` VARCHAR(32) NOT NULL COMMENT '触发状态',
  `execution_id` BIGINT NULL COMMENT '关联执行实例 ID',
  `trigger_dedupe_key` VARCHAR(191) NOT NULL COMMENT '统一防重键（非空）',
  `idempotency_key` VARCHAR(128) NULL COMMENT '外部请求幂等键',
  `skip_reason` VARCHAR(128) NULL COMMENT '跳过原因编码',
  `failure_reason` VARCHAR(512) NULL COMMENT '失败原因',
  `trigger_metadata` JSON NULL COMMENT '触发扩展信息',
  `operator_id` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_trigger_dedupe` (`trigger_dedupe_key`),
  UNIQUE KEY `uk_trigger_code` (`trigger_code`),
  KEY `idx_trigger_job_time` (`job_id`, `triggered_at`),
  KEY `idx_trigger_schedule_time` (`job_id`, `schedule_id`, `scheduled_at`),
  KEY `idx_trigger_execution` (`execution_id`),
  KEY `idx_trigger_app_time` (`app_id`, `triggered_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='触发记录表';

-- ---------------------------------------------------------------
-- exe_execution  执行实例表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_execution` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `job_id` BIGINT NOT NULL COMMENT '任务 ID',
  `schedule_id` BIGINT NULL COMMENT '调度计划 ID',
  `trigger_id` BIGINT NOT NULL COMMENT '触发记录 ID',
  `execution_no` VARCHAR(64) NOT NULL COMMENT '执行编号（全局唯一）',
  `idempotency_key` VARCHAR(128) NULL COMMENT '业务幂等键',
  `execution_status` VARCHAR(32) NOT NULL COMMENT '执行状态',
  `execution_type` VARCHAR(32) NOT NULL COMMENT '执行类型',
  `priority` INT NOT NULL COMMENT '执行优先级',
  `scheduled_at` DATETIME(3) NULL COMMENT '原计划执行时间',
  `queued_at` DATETIME(3) NULL COMMENT '进入待执行队列时间',
  `claim_deadline_at` DATETIME(3) NULL COMMENT '领取超时判定时间（分发后开始计时）',
  `started_at` DATETIME(3) NULL COMMENT '首次开始时间',
  `finished_at` DATETIME(3) NULL COMMENT '最终结束时间',
  `timeout_seconds` INT NOT NULL COMMENT '执行超时时间',
  `max_attempts` INT NOT NULL COMMENT '最大尝试次数',
  `attempt_count` INT NOT NULL COMMENT '已创建尝试次数',
  `current_attempt_id` BIGINT NULL COMMENT '当前有效 Attempt ID',
  `current_attempt_no` INT NOT NULL COMMENT '当前 Attempt 编号',
  `job_version_no` INT NOT NULL COMMENT '任务版本',
  `input_snapshot` JSON NULL COMMENT '执行输入快照',
  `output_summary` JSON NULL COMMENT '执行结果摘要',
  `error_code` VARCHAR(64) NULL COMMENT '最终错误编码',
  `error_message` VARCHAR(1024) NULL COMMENT '最终错误信息',
  `cancel_requested_at` DATETIME(3) NULL COMMENT '取消请求时间',
  `status_version` BIGINT NOT NULL COMMENT '状态版本（每次状态变更 +1）',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_execution_no` (`execution_no`),
  UNIQUE KEY `uk_execution_idempotency` (`app_id`, `idempotency_key`),
  KEY `idx_execution_job_status` (`job_id`, `execution_status`, `created_at`),
  KEY `idx_execution_app_status` (`app_id`, `execution_status`, `created_at`),
  KEY `idx_execution_queue` (`execution_status`, `priority`, `queued_at`),
  KEY `idx_execution_claim` (`execution_status`, `claim_deadline_at`),
  KEY `idx_execution_created` (`created_at`),
  KEY `idx_execution_schedule` (`schedule_id`, `scheduled_at`),
  KEY `idx_execution_trigger` (`trigger_id`),
  KEY `idx_execution_current_attempt` (`current_attempt_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行实例表';

-- ---------------------------------------------------------------
-- exe_execution_attempt  执行尝试表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_execution_attempt` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `execution_id` BIGINT NOT NULL COMMENT 'Execution ID',
  `attempt_no` INT NOT NULL COMMENT '尝试序号',
  `attempt_status` VARCHAR(32) NOT NULL COMMENT 'Attempt 状态',
  `executor_id` BIGINT NULL COMMENT '执行器 ID',
  `executor_instance_id` BIGINT NULL COMMENT '执行器节点 ID（对应 exe_executor_node.id）',
  `worker_task_id` VARCHAR(128) NULL COMMENT '执行器本地任务标识',
  `lease_version` BIGINT NOT NULL COMMENT '租约版本 / Fencing Token',
  `lease_acquired_at` DATETIME(3) NULL COMMENT '租约获取时间',
  `lease_expire_at` DATETIME(3) NULL COMMENT '租约过期时间',
  `heartbeat_at` DATETIME(3) NULL COMMENT '最近心跳时间',
  `started_at` DATETIME(3) NULL COMMENT '执行开始时间',
  `finished_at` DATETIME(3) NULL COMMENT '执行结束时间',
  `duration_ms` BIGINT NULL COMMENT '执行耗时',
  `retry_reason` VARCHAR(128) NULL COMMENT '重试原因',
  `error_code` VARCHAR(64) NULL COMMENT '错误编码',
  `error_message` VARCHAR(1024) NULL COMMENT '错误信息',
  `result_id` BIGINT NULL COMMENT '结果记录 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_execution_attempt` (`execution_id`, `attempt_no`),
  KEY `idx_attempt_executor` (`executor_id`, `attempt_status`),
  KEY `idx_attempt_lease` (`attempt_status`, `lease_expire_at`),
  KEY `idx_attempt_execution_status` (`execution_id`, `attempt_status`),
  KEY `idx_attempt_created` (`created_at`),
  KEY `idx_attempt_executor_instance` (`executor_instance_id`),
  KEY `idx_attempt_result` (`result_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行尝试表';

-- ---------------------------------------------------------------
-- exe_execution_result  执行结果表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_execution_result` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `execution_id` BIGINT NOT NULL COMMENT 'Execution ID',
  `attempt_id` BIGINT NOT NULL COMMENT 'Attempt ID',
  `result_status` VARCHAR(32) NOT NULL COMMENT 'SUCCESS / FAILURE',
  `result_type` VARCHAR(32) NOT NULL COMMENT 'JSON / TEXT / FILE / REFERENCE',
  `result_summary` JSON NULL COMMENT '结果摘要',
  `result_uri` VARCHAR(1024) NULL COMMENT '对象存储地址',
  `content_hash` VARCHAR(128) NULL COMMENT '内容哈希',
  `content_size` BIGINT NULL COMMENT '内容大小',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_result_attempt` (`attempt_id`),
  KEY `idx_result_execution` (`execution_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行结果表';

-- ---------------------------------------------------------------
-- exe_execution_event  执行事件表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_execution_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `execution_id` BIGINT NOT NULL COMMENT 'Execution ID',
  `attempt_id` BIGINT NULL COMMENT 'Attempt ID',
  `event_type` VARCHAR(64) NOT NULL COMMENT '事件类型',
  `old_status` VARCHAR(32) NULL COMMENT '变更前状态',
  `new_status` VARCHAR(32) NULL COMMENT '变更后状态',
  `event_source` VARCHAR(64) NOT NULL COMMENT '事件来源',
  `event_data` JSON NULL COMMENT '扩展数据',
  `trace_id` VARCHAR(128) NULL COMMENT '链路追踪 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '事件时间',
  PRIMARY KEY (`id`),
  KEY `idx_event_execution_time` (`execution_id`, `created_at`),
  KEY `idx_event_attempt_time` (`attempt_id`, `created_at`),
  KEY `idx_execution_event_event_type_time` (`event_type`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行事件表';

-- ---------------------------------------------------------------
-- exe_execution_log  执行日志索引表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_execution_log` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `execution_id` BIGINT NOT NULL COMMENT 'Execution ID',
  `attempt_id` BIGINT NULL COMMENT 'Attempt ID',
  `log_source` VARCHAR(32) NOT NULL COMMENT 'EXECUTOR / SCHEDULER / CONSUMER',
  `log_level` VARCHAR(16) NOT NULL COMMENT 'INFO / WARN / ERROR',
  `storage_type` VARCHAR(32) NOT NULL COMMENT 'OBJECT_STORAGE / LOG_PLATFORM',
  `storage_uri` VARCHAR(1024) NOT NULL COMMENT '日志位置',
  `log_size` BIGINT NULL COMMENT '日志大小',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_log_execution` (`execution_id`, `created_at`),
  KEY `idx_log_attempt` (`attempt_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行日志索引表';

-- ---------------------------------------------------------------
-- evt_outbox_event  事务 Outbox 事件表   [DB-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `evt_outbox_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `event_id` VARCHAR(64) NOT NULL COMMENT '事件唯一标识（生产端生成，供消费端幂等）',
  `aggregate_type` VARCHAR(64) NOT NULL COMMENT '聚合类型（EXECUTION / JOB / MESSAGE / RECOVERY 等）',
  `aggregate_id` VARCHAR(64) NOT NULL COMMENT '聚合 ID',
  `event_type` VARCHAR(64) NOT NULL COMMENT '事件类型（如 EXECUTION_CREATED）',
  `event_version` INT NOT NULL DEFAULT 1 COMMENT '事件结构版本',
  `topic_code` VARCHAR(150) NOT NULL COMMENT '目标逻辑主题编码（对应 msg_topic.topic_code）',
  `partition_key` VARCHAR(255) NULL COMMENT '分区键（业务键），保证同聚合有序',
  `payload` JSON NOT NULL COMMENT '待发布事件内容',
  `publish_status` VARCHAR(16) NOT NULL DEFAULT 'PENDING' COMMENT '发布状态（与全库状态字段统一为字符串枚举）',
  `retry_count` INT NOT NULL DEFAULT 0 COMMENT '已重试次数',
  `next_retry_at` DATETIME(3) NULL COMMENT '下次重试时间（退避后）',
  `claimed_by` VARCHAR(100) NULL COMMENT '抢占该事件的 Relay 实例',
  `lease_until` DATETIME(3) NULL COMMENT '抢占租约到期时间（与 DB-07/DB-08 同名同义）',
  `published_at` DATETIME(3) NULL COMMENT '发布成功时间',
  `last_error_code` VARCHAR(100) NULL COMMENT '最近错误码',
  `last_error_message` VARCHAR(1000) NULL COMMENT '最近错误信息',
  `trace_id` VARCHAR(100) NULL COMMENT '链路追踪 ID',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间（即业务事务提交时间）',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `uk_event_id` UNIQUE NULL COMMENT '事件唯一（生产端幂等 + 消费端识别）',
  `idx_outbox_pending` NORMAL NULL COMMENT 'Relay 扫描（**核心索引**）',
  `idx_outbox_claim` NORMAL NULL COMMENT '超租约回收扫描',
  `idx_outbox_aggregate` NORMAL NULL COMMENT '按聚合追踪事件',
  `idx_outbox_created` NORMAL NULL COMMENT '积压时长统计与清理',
  `uk_event_id` UNIQUE NULL COMMENT '事件唯一（生产端幂等）',
  `idx_outbox_pending` NORMAL NULL COMMENT 'Relay 扫描（核心）',
  `idx_outbox_claim` NORMAL NULL COMMENT '超租约回收',
  `idx_outbox_aggregate` NORMAL NULL COMMENT '按聚合追踪',
  `idx_outbox_created` NORMAL NULL COMMENT '积压与清理',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_outbox_event_id` (`event_id`),
  KEY `idx_outbox_pending` (`publish_status`, `next_retry_at`),
  KEY `idx_outbox_claim` (`publish_status`, `lease_until`),
  KEY `idx_outbox_aggregate` (`aggregate_type`, `aggregate_id`),
  KEY `idx_outbox_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='事务 Outbox 事件表';
