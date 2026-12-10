-- ============================================================
-- DJMP  监控告警与审计（DB-08）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- mon_alert_rule  告警规则表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_alert_rule` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `rule_code` VARCHAR(128) NULL COMMENT '规则编码',
  `rule_name` VARCHAR(128) NULL COMMENT '规则名称',
  `rule_description` VARCHAR(512) NULL COMMENT '规则描述',
  `rule_type` VARCHAR(32) NULL COMMENT '规则类型',
  `source_type` VARCHAR(32) NULL COMMENT '指标来源类型',
  `target_type` VARCHAR(32) NULL COMMENT '监控对象类型',
  `severity` VARCHAR(16) NULL COMMENT '告警级别',
  `expression` TEXT NULL COMMENT '告警表达式',
  `threshold_config` JSON NULL COMMENT '阈值配置',
  `duration_seconds` INT NULL DEFAULT 0 COMMENT '持续触发时间',
  `recovery_expression` TEXT NULL COMMENT '恢复表达式',
  `notification_config` JSON NULL COMMENT '通知策略快照配置',
  `evaluation_interval_seconds` INT NULL COMMENT '评估周期',
  `external_rule_id` VARCHAR(128) NULL COMMENT '外部监控规则 ID',
  `rule_version` INT NULL DEFAULT 1 COMMENT '规则版本',
  `status` VARCHAR(16) NULL DEFAULT 'ENABLED' COMMENT '规则状态',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '修改人',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间',
  `uk_rule_code` UNIQUE NULL COMMENT '规则编码唯一（含逻辑删除）',
  `idx_status_type` INDEX NULL COMMENT '查询启用规则',
  `idx_target_type` INDEX NULL COMMENT '按对象查规则',
  `idx_updated_at` INDEX NULL COMMENT '增量同步规则',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rule_code` (`rule_code`, `deleted_at`),
  KEY `idx_status_type` (`status`, `rule_type`),
  KEY `idx_target_type` (`target_type`, `status`),
  KEY `idx_updated_at` (`updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='告警规则表';

-- ---------------------------------------------------------------
-- mon_alert_record  告警记录表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_alert_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `alert_no` VARCHAR(64) NULL COMMENT '告警编号',
  `fingerprint` VARCHAR(128) NULL COMMENT '告警指纹（稳定）',
  `active_fingerprint` VARCHAR(128) NULL COMMENT '活跃告警唯一标识（见 §6.5）',
  `rule_id` BIGINT NULL COMMENT '关联规则 ID',
  `rule_code` VARCHAR(128) NULL COMMENT '规则编码快照',
  `rule_version` INT NULL COMMENT '规则版本快照',
  `alert_name` VARCHAR(128) NULL COMMENT '告警名称快照',
  `alert_description` VARCHAR(512) NULL COMMENT '告警描述',
  `severity` VARCHAR(16) NULL COMMENT '告警级别',
  `source_type` VARCHAR(32) NULL COMMENT '告警来源',
  `target_type` VARCHAR(32) NULL COMMENT '目标类型',
  `target_id` VARCHAR(128) NULL COMMENT '目标标识',
  `target_name` VARCHAR(128) NULL COMMENT '目标名称快照',
  `application_id` BIGINT NULL COMMENT '所属应用 ID',
  `environment` VARCHAR(32) NULL COMMENT '环境',
  `alert_labels` JSON NULL COMMENT '告警标签',
  `alert_annotations` JSON NULL COMMENT '告警说明',
  `metric_snapshot` JSON NULL COMMENT '触发时指标摘要',
  `external_alert_id` VARCHAR(128) NULL COMMENT '外部告警 ID',
  `external_alert_url` VARCHAR(1024) NULL COMMENT '外部告警详情链接',
  `status` VARCHAR(24) NULL DEFAULT 'FIRING' COMMENT '告警事实状态',
  `first_fired_at` DATETIME(3) NULL COMMENT '首次触发时间',
  `last_fired_at` DATETIME(3) NULL COMMENT '最近触发时间',
  `recovered_at` DATETIME(3) NULL COMMENT '恢复时间',
  `acknowledged_at` DATETIME(3) NULL COMMENT '确认时间',
  `acknowledged_by` BIGINT NULL COMMENT '确认人',
  `resolved_at` DATETIME(3) NULL COMMENT '关闭时间',
  `resolved_by` BIGINT NULL COMMENT '关闭人',
  `occurrence_count` INT NULL DEFAULT 1 COMMENT '触发次数',
  `version` BIGINT NULL DEFAULT 0 COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `uk_alert_no` UNIQUE NULL COMMENT '告警编号唯一',
  `uk_active_fingerprint` UNIQUE NULL COMMENT '**活跃告警防重（核心）**',
  `idx_status_severity` INDEX NULL COMMENT '告警列表',
  `idx_target` INDEX NULL COMMENT '按目标查',
  `idx_application` INDEX NULL COMMENT '按应用查',
  `idx_rule` INDEX NULL COMMENT '按规则查',
  `idx_created_at` INDEX NULL COMMENT '时间范围',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_alert_no` (`alert_no`),
  UNIQUE KEY `uk_active_fingerprint` (`active_fingerprint`),
  KEY `idx_status_severity` (`status`, `severity`, `first_fired_at`),
  KEY `idx_target` (`target_type`, `target_id`, `first_fired_at`),
  KEY `idx_application` (`application_id`, `environment`, `first_fired_at`),
  KEY `idx_rule` (`rule_id`, `first_fired_at`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='告警记录表';

-- ---------------------------------------------------------------
-- mon_alert_event  告警事件历史表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_alert_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `event_no` VARCHAR(64) NULL COMMENT '事件编号',
  `event_id` VARCHAR(128) NULL COMMENT '幂等事件标识',
  `alert_id` BIGINT NULL COMMENT '告警记录 ID',
  `alert_no` VARCHAR(64) NULL COMMENT '告警编号快照',
  `event_type` VARCHAR(32) NULL COMMENT '事件类型',
  `old_status` VARCHAR(24) NULL COMMENT '变更前状态',
  `new_status` VARCHAR(24) NULL COMMENT '变更后状态',
  `event_source` VARCHAR(32) NULL COMMENT '事件来源',
  `operator_type` VARCHAR(16) NULL DEFAULT 'SYSTEM' COMMENT '操作者类型',
  `operator_id` BIGINT NULL COMMENT '操作者 ID',
  `operator_name` VARCHAR(128) NULL COMMENT '操作者名称快照',
  `reason` VARCHAR(512) NULL COMMENT '变更原因',
  `event_data` JSON NULL COMMENT '事件扩展数据',
  `trace_id` VARCHAR(64) NULL COMMENT '链路追踪 ID',
  `occurred_at` DATETIME(3) NULL COMMENT '事件发生时间',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '入库时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='告警事件历史表';

-- ---------------------------------------------------------------
-- mon_alert_silence  告警静默表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_alert_silence` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `silence_no` VARCHAR(64) NULL COMMENT '静默编号',
  `silence_name` VARCHAR(128) NULL COMMENT '静默名称',
  `silence_type` VARCHAR(32) NULL COMMENT '静默类型',
  `match_rule` JSON NULL COMMENT '告警匹配条件',
  `severity_filter` JSON NULL COMMENT '级别过滤',
  `start_at` DATETIME(3) NULL COMMENT '开始时间',
  `end_at` DATETIME(3) NULL COMMENT '结束时间',
  `status` VARCHAR(16) NULL DEFAULT 'ENABLED' COMMENT '状态',
  `silence_reason` VARCHAR(512) NULL COMMENT '静默原因',
  `created_by` BIGINT NULL COMMENT '创建人',
  `canceled_by` BIGINT NULL COMMENT '取消人',
  `canceled_at` DATETIME(3) NULL COMMENT '取消时间',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `uk_silence_no` UNIQUE NULL COMMENT '静默编号唯一',
  `idx_status_time` INDEX NULL COMMENT '查询生效静默',
  `idx_created_by` INDEX NULL COMMENT '按创建人查',
  `idx_end_at` INDEX NULL COMMENT '到期清理',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_silence_no` (`silence_no`),
  KEY `idx_status_time` (`status`, `start_at`, `end_at`),
  KEY `idx_created_by` (`created_by`, `created_at`),
  KEY `idx_end_at` (`end_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='告警静默表';

-- ---------------------------------------------------------------
-- mon_notification_channel  通知渠道表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_notification_channel` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `channel_code` VARCHAR(128) NULL COMMENT '渠道编码',
  `channel_name` VARCHAR(128) NULL COMMENT '渠道名称',
  `channel_type` VARCHAR(32) NULL COMMENT '渠道类型',
  `provider_code` VARCHAR(64) NULL COMMENT '服务商编码',
  `channel_config` JSON NULL COMMENT '非敏感配置',
  `credential_ref` VARCHAR(256) NULL COMMENT '密钥引用',
  `credential_version` VARCHAR(64) NULL COMMENT '密钥版本',
  `timeout_seconds` INT NULL DEFAULT 10 COMMENT '请求超时',
  `max_retry_count` INT NULL DEFAULT 3 COMMENT '最大重试次数',
  `status` VARCHAR(16) NULL DEFAULT 'ENABLED' COMMENT '渠道状态',
  `last_test_at` DATETIME(3) NULL COMMENT '最近测试时间',
  `last_test_status` VARCHAR(16) NULL COMMENT '最近测试结果',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '修改人',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间',
  `uk_channel_code` UNIQUE NULL COMMENT '渠道编码唯一',
  `idx_channel_type` INDEX NULL COMMENT '按类型查',
  `idx_status` INDEX NULL COMMENT '查可用渠道',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_channel_code` (`channel_code`, `deleted_at`),
  KEY `idx_channel_type` (`channel_type`, `status`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='通知渠道表';

-- ---------------------------------------------------------------
-- mon_notification_record  通知投递记录表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_notification_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `notification_no` VARCHAR(64) NULL COMMENT '通知编号',
  `idempotency_key` VARCHAR(128) NULL COMMENT '投递幂等键',
  `alert_id` BIGINT NULL COMMENT '告警 ID',
  `alert_event_id` BIGINT NULL COMMENT '告警事件 ID',
  `alert_no` VARCHAR(64) NULL COMMENT '告警编号快照',
  `channel_id` BIGINT NULL COMMENT '通知渠道 ID',
  `channel_code` VARCHAR(128) NULL COMMENT '渠道编码快照',
  `channel_type` VARCHAR(32) NULL COMMENT '渠道类型快照',
  `provider_code` VARCHAR(64) NULL COMMENT '服务商编码快照',
  `recipient` VARCHAR(512) NULL COMMENT '接收对象（需脱敏）',
  `template_code` VARCHAR(128) NULL COMMENT '通知模板编码',
  `template_version` VARCHAR(64) NULL COMMENT '模板版本',
  `payload_snapshot` JSON NULL COMMENT '通知内容快照',
  `status` VARCHAR(24) NULL DEFAULT 'PENDING' COMMENT '投递状态',
  `retry_count` INT NULL DEFAULT 0 COMMENT '已重试次数',
  `max_retry_count` INT NULL DEFAULT 3 COMMENT '最大重试次数',
  `next_retry_at` DATETIME(3) NULL COMMENT '下次重试时间',
  `claimed_by` VARCHAR(128) NULL COMMENT '领取实例（与 DB-04/DB-07 同名同义）',
  `lease_until` DATETIME(3) NULL COMMENT '租约到期时间',
  `lease_version` BIGINT NULL DEFAULT 0 COMMENT '租约版本（fencing token）',
  `provider_request_id` VARCHAR(128) NULL COMMENT '服务商请求 ID',
  `provider_response_code` VARCHAR(64) NULL COMMENT '服务商响应编码',
  `provider_response_summary` VARCHAR(1024) NULL COMMENT '脱敏响应摘要',
  `last_error_code` VARCHAR(64) NULL COMMENT '最近错误编码',
  `last_error_message` VARCHAR(1024) NULL COMMENT '最近错误信息',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `sent_at` DATETIME(3) NULL COMMENT '发送时间',
  `completed_at` DATETIME(3) NULL COMMENT '完成时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `uk_notification_no` UNIQUE NULL COMMENT '通知编号唯一',
  `uk_idempotency_key` UNIQUE NULL COMMENT '投递防重',
  `idx_status_retry` INDEX NULL COMMENT '待投递扫描（**核心**）',
  `idx_lease_until` INDEX NULL COMMENT '超租约回收',
  `idx_alert` INDEX NULL COMMENT '按告警查通知',
  `idx_channel` INDEX NULL COMMENT '按渠道查',
  `idx_created_at` INDEX NULL COMMENT '历史查询',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_notification_no` (`notification_no`),
  UNIQUE KEY `uk_idempotency_key` (`idempotency_key`),
  KEY `idx_status_retry` (`status`, `next_retry_at`),
  KEY `idx_lease_until` (`lease_until`),
  KEY `idx_alert` (`alert_id`, `created_at`),
  KEY `idx_channel` (`channel_id`, `created_at`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='通知投递记录表';

-- ---------------------------------------------------------------
-- sys_audit_log  系统审计日志表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_audit_log` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `audit_no` VARCHAR(64) NULL COMMENT '审计编号',
  `event_id` VARCHAR(128) NULL COMMENT '审计事件唯一标识',
  `operator_type` VARCHAR(16) NULL COMMENT '操作者类型',
  `operator_id` BIGINT NULL COMMENT '操作者 ID',
  `operator_name` VARCHAR(128) NULL COMMENT '操作者名称快照',
  `application_id` BIGINT NULL COMMENT '应用 ID',
  `application_code` VARCHAR(128) NULL COMMENT '应用编码快照',
  `module_code` VARCHAR(64) NULL COMMENT '业务模块',
  `action_code` VARCHAR(128) NULL COMMENT '操作编码',
  `action_name` VARCHAR(128) NULL COMMENT '操作名称',
  `resource_type` VARCHAR(64) NULL COMMENT '资源类型',
  `resource_id` VARCHAR(128) NULL COMMENT '资源 ID',
  `resource_name` VARCHAR(256) NULL COMMENT '资源名称快照',
  `request_id` VARCHAR(128) NULL COMMENT '请求 ID',
  `trace_id` VARCHAR(64) NULL COMMENT '链路追踪 ID',
  `client_ip` VARCHAR(64) NULL COMMENT '客户端 IP',
  `user_agent` VARCHAR(512) NULL COMMENT '客户端信息',
  `action_result` VARCHAR(16) NULL COMMENT '操作结果',
  `failure_code` VARCHAR(64) NULL COMMENT '失败编码',
  `failure_reason` VARCHAR(512) NULL COMMENT '失败原因',
  `before_data` JSON NULL COMMENT '操作前数据摘要',
  `after_data` JSON NULL COMMENT '操作后数据摘要',
  `change_summary` VARCHAR(1024) NULL COMMENT '变更摘要',
  `operator_reason` VARCHAR(512) NULL COMMENT '操作原因',
  `occurred_at` DATETIME(3) NULL COMMENT '操作发生时间',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '入库时间',
  `uk_audit_no` UNIQUE NULL COMMENT '审计编号唯一',
  `uk_event_id` UNIQUE NULL COMMENT '审计事件防重',
  `idx_operator_time` INDEX NULL COMMENT '按操作人查',
  `idx_action_time` INDEX NULL COMMENT '按操作类型查',
  `idx_resource` INDEX NULL COMMENT '按资源追踪',
  `idx_module_time` INDEX NULL COMMENT '按模块查',
  `idx_trace_id` INDEX NULL COMMENT '按链路查',
  `idx_request_id` INDEX NULL COMMENT '按请求查',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_audit_no` (`audit_no`),
  UNIQUE KEY `uk_event_id` (`event_id`),
  KEY `idx_operator_time` (`operator_id`, `occurred_at`),
  KEY `idx_action_time` (`action_code`, `occurred_at`),
  KEY `idx_resource` (`resource_type`, `resource_id`, `occurred_at`),
  KEY `idx_module_time` (`module_code`, `occurred_at`),
  KEY `idx_trace_id` (`trace_id`),
  KEY `idx_request_id` (`request_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统审计日志表';

-- ---------------------------------------------------------------
-- mon_metric_snapshot  指标聚合快照表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mon_metric_snapshot` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `application_id` BIGINT NULL COMMENT '应用 ID（0 = 平台级）',
  `metric_key` VARCHAR(128) NULL COMMENT '指标键',
  `dimension_type` VARCHAR(32) NULL COMMENT '维度类型',
  `dimension_id` VARCHAR(128) NULL DEFAULT '0' COMMENT '维度标识（平台级写 ''0''，不用 NULL）',
  `bucket_type` VARCHAR(16) NULL COMMENT '桶类型',
  `bucket_time` DATETIME(3) NULL COMMENT '桶起始时间',
  `metric_value` DECIMAL(20,4) NULL COMMENT '聚合值',
  `sample_count` INT NULL COMMENT '样本数',
  `min_value` DECIMAL(20,4) NULL COMMENT '最小值',
  `max_value` DECIMAL(20,4) NULL COMMENT '最大值',
  `unit` VARCHAR(32) NULL COMMENT '单位',
  `source_type` VARCHAR(32) NULL COMMENT '数据来源',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '修改时间',
  `uk_metric_bucket` UNIQUE NULL COMMENT '快照防重（聚合任务幂等）',
  `idx_app_bucket_time` INDEX NULL COMMENT '工作台查询（**核心**）',
  `idx_metric_time` INDEX NULL COMMENT '按指标查趋势',
  `idx_created_at` INDEX NULL COMMENT '清理',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_metric_bucket` (`application_id`, `metric_key`, `dimension_type`, `dimension_id`, `bucket_type`, `bucket_time`),
  KEY `idx_app_bucket_time` (`application_id`, `bucket_type`, `bucket_time`),
  KEY `idx_metric_time` (`metric_key`, `bucket_time`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='指标聚合快照表';

-- ---------------------------------------------------------------
-- sys_audit_security_event  安全事件表   [DB-08]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_audit_security_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `event_no` VARCHAR(64) NULL COMMENT '事件编号',
  `event_id` VARCHAR(128) NULL COMMENT '幂等事件标识',
  `event_type` VARCHAR(32) NULL COMMENT '安全事件类型',
  `severity` VARCHAR(16) NULL COMMENT '严重级别',
  `principal_type` VARCHAR(16) NULL COMMENT '主体类型',
  `principal_id` VARCHAR(128) NULL COMMENT '主体标识',
  `principal_name` VARCHAR(128) NULL COMMENT '主体名称快照',
  `application_id` BIGINT NULL COMMENT '应用 ID',
  `source_ip` VARCHAR(64) NULL COMMENT '来源 IP',
  `user_agent` VARCHAR(512) NULL COMMENT '客户端信息',
  `resource_type` VARCHAR(64) NULL COMMENT '目标资源类型',
  `resource_id` VARCHAR(128) NULL COMMENT '目标资源 ID',
  `action_code` VARCHAR(128) NULL COMMENT '被拒绝或异常的动作',
  `event_detail` JSON NULL COMMENT '事件详情（脱敏）',
  `risk_score` INT NULL COMMENT '风险评分',
  `blocked` TINYINT NULL DEFAULT 0 COMMENT '是否已阻断',
  `handled` TINYINT NULL DEFAULT 0 COMMENT '是否已处理',
  `handled_by` BIGINT NULL COMMENT '处理人',
  `handled_at` DATETIME(3) NULL COMMENT '处理时间',
  `trace_id` VARCHAR(64) NULL COMMENT '链路追踪 ID',
  `occurred_at` DATETIME(3) NULL COMMENT '发生时间',
  `created_at` DATETIME(3) NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '入库时间',
  `uk_security_event_no` UNIQUE NULL COMMENT '事件编号唯一',
  `uk_security_event_id` UNIQUE NULL COMMENT '事件防重',
  `idx_type_time` INDEX NULL COMMENT '按类型统计',
  `idx_ip_time` INDEX NULL COMMENT '按 IP 追查',
  `idx_principal_time` INDEX NULL COMMENT '按主体追查',
  `idx_severity_handled` INDEX NULL COMMENT '待处理安全事件',
  `idx_occurred_at` INDEX NULL COMMENT '时间范围与清理',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_security_event_no` (`event_no`),
  UNIQUE KEY `uk_security_event_id` (`event_id`),
  KEY `idx_type_time` (`event_type`, `occurred_at`),
  KEY `idx_ip_time` (`source_ip`, `occurred_at`),
  KEY `idx_principal_time` (`principal_id`, `occurred_at`),
  KEY `idx_severity_handled` (`severity`, `handled`, `occurred_at`),
  KEY `idx_occurred_at` (`occurred_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='安全事件表';
