-- ============================================================
-- DJMP  任务定义与调度计划（DB-03）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- job_definition  任务定义表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `job_definition` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '所属应用',
  `job_code` VARCHAR(100) NOT NULL COMMENT '任务编码',
  `job_name` VARCHAR(128) NOT NULL COMMENT '任务名称',
  `job_description` VARCHAR(512) NULL COMMENT '描述',
  `job_type` VARCHAR(32) NOT NULL COMMENT '任务类型',
  `handler_name` VARCHAR(128) NULL COMMENT 'Handler 标识',
  `endpoint` VARCHAR(512) NULL COMMENT 'HTTP 任务地址',
  `http_method` VARCHAR(16) NULL COMMENT 'HTTP 方法',
  `execution_mode` VARCHAR(32) NOT NULL COMMENT '执行模式',
  `executor_group_id` BIGINT NULL COMMENT '目标执行器组',
  `job_status` VARCHAR(32) NOT NULL COMMENT '任务状态',
  `priority` INT NOT NULL COMMENT '优先级',
  `timeout_seconds` INT NOT NULL COMMENT '执行超时',
  `max_retry_count` INT NOT NULL COMMENT '最大重试次数',
  `retry_policy_id` BIGINT NULL COMMENT '重试策略（为空用默认）',
  `concurrency_policy` VARCHAR(32) NOT NULL COMMENT '并发策略',
  `routing_strategy` VARCHAR(32) NOT NULL COMMENT '路由策略',
  `executor_selector_json` JSON NULL COMMENT '执行器标签选择条件',
  `parameter_schema_json` JSON NULL COMMENT '参数 Schema',
  `current_version` INT NOT NULL COMMENT '当前任务版本',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `deleted_at` DATETIME(3) NULL COMMENT '归档 / 逻辑删除时间',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_app_job_code` (`app_id`, `job_code`, `deleted_at`),
  KEY `idx_job_status` (`app_id`, `job_status`),
  KEY `idx_job_type` (`app_id`, `job_type`),
  KEY `idx_job_executor_group` (`executor_group_id`),
  KEY `idx_job_retry_policy` (`retry_policy_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='任务定义表';

-- ---------------------------------------------------------------
-- job_parameter  任务参数配置表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `job_parameter` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `job_id` BIGINT NOT NULL COMMENT '任务 ID',
  `parameter_key` VARCHAR(128) NOT NULL COMMENT '参数名',
  `parameter_type` VARCHAR(32) NOT NULL COMMENT 'STRING / NUMBER / BOOLEAN / OBJECT / ARRAY',
  `parameter_value` JSON NOT NULL COMMENT '参数值',
  `required` TINYINT NOT NULL COMMENT '是否必填',
  `sensitive` TINYINT NOT NULL COMMENT '是否敏感',
  `description` VARCHAR(255) NULL COMMENT '说明',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_job_parameter` (`job_id`, `parameter_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='任务参数配置表';

-- ---------------------------------------------------------------
-- job_version  任务版本快照表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `job_version` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `job_id` BIGINT NOT NULL COMMENT '任务 ID',
  `version_no` INT NOT NULL COMMENT '版本号',
  `snapshot_json` JSON NOT NULL COMMENT '任务配置完整快照',
  `change_summary` VARCHAR(512) NULL COMMENT '变更说明',
  `created_by` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_job_version` (`job_id`, `version_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='任务版本快照表';

-- ---------------------------------------------------------------
-- sch_schedule  调度计划表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sch_schedule` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `job_id` BIGINT NOT NULL COMMENT '任务 ID',
  `schedule_name` VARCHAR(128) NOT NULL COMMENT '计划名称',
  `schedule_type` VARCHAR(32) NOT NULL COMMENT '调度类型',
  `schedule_expression` VARCHAR(255) NULL COMMENT 'Cron / 间隔表达式',
  `timezone` VARCHAR(64) NOT NULL COMMENT '调度时区',
  `start_at` DATETIME(3) NULL COMMENT '生效开始',
  `end_at` DATETIME(3) NULL COMMENT '生效结束',
  `next_fire_at` DATETIME(3) NULL COMMENT '下次计划触发（游标）',
  `last_fire_at` DATETIME(3) NULL COMMENT '最近触发（游标）',
  `misfire_policy` VARCHAR(32) NOT NULL COMMENT '错过触发策略',
  `misfire_max_count` INT NULL COMMENT 'FIRE_ALL 补偿上限',
  `overlap_policy` VARCHAR(32) NOT NULL COMMENT '触发重叠策略',
  `schedule_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / PAUSED / DISABLED',
  `schedule_version` INT NOT NULL COMMENT '当前调度版本',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  PRIMARY KEY (`id`),
  KEY `idx_schedule_due` (`schedule_status`, `next_fire_at`),
  KEY `idx_schedule_job` (`job_id`, `schedule_status`),
  KEY `idx_schedule_app` (`app_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='调度计划表';

-- ---------------------------------------------------------------
-- sch_schedule_version  调度版本表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sch_schedule_version` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `schedule_id` BIGINT NOT NULL COMMENT '调度计划 ID',
  `version_no` INT NOT NULL COMMENT '调度版本',
  `expression_snapshot` VARCHAR(255) NULL COMMENT '表达式快照',
  `timezone_snapshot` VARCHAR(64) NOT NULL COMMENT '时区快照',
  `policy_snapshot_json` JSON NOT NULL COMMENT 'misfire / overlap 等策略',
  `effective_at` DATETIME(3) NOT NULL COMMENT '版本生效时间',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_schedule_version` (`schedule_id`, `version_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='调度版本表';

-- ---------------------------------------------------------------
-- sch_schedule_history  调度变更历史表   [DB-03]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sch_schedule_history` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `schedule_id` BIGINT NOT NULL COMMENT '调度计划 ID',
  `old_version` INT NULL COMMENT '旧版本',
  `new_version` INT NOT NULL COMMENT '新版本',
  `change_type` VARCHAR(32) NOT NULL COMMENT 'CREATE / UPDATE / PAUSE / RESUME / DISABLE',
  `old_snapshot` JSON NULL COMMENT '变更前',
  `new_snapshot` JSON NOT NULL COMMENT '变更后',
  `change_reason` VARCHAR(512) NULL COMMENT '变更原因',
  `operator_id` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '变更时间',
  PRIMARY KEY (`id`),
  KEY `idx_sch_history` (`schedule_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='调度变更历史表';
