-- ============================================================
-- DJMP  执行器与节点管理（DB-05）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- exe_executor_group  执行器分组表   [DB-05]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_executor_group` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `group_code` VARCHAR(100) NOT NULL COMMENT '执行器分组编码',
  `group_name` VARCHAR(150) NOT NULL COMMENT '执行器分组名称',
  `application_id` BIGINT NOT NULL COMMENT '所属应用 ID',
  `environment` VARCHAR(32) NOT NULL COMMENT '部署环境',
  `description` VARCHAR(500) NULL COMMENT '分组描述',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '分组状态',
  `default_concurrency` INT NOT NULL DEFAULT 10 COMMENT '默认并发容量',
  `max_concurrency` INT NOT NULL DEFAULT 100 COMMENT '分组最大并发容量',
  `load_balance_strategy` VARCHAR(32) NOT NULL DEFAULT 'LEAST_LOAD' COMMENT '节点负载均衡策略',
  `config_json` JSON NULL COMMENT '分组扩展配置',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间；NULL=未删除',
  `uk_application_env_group` UNIQUE NULL COMMENT '分组编码作用域唯一（含逻辑删除）',
  `idx_application_id` NORMAL NULL COMMENT '按应用查询',
  `idx_status` NORMAL NULL COMMENT '按状态筛选',
  `idx_environment` NORMAL NULL COMMENT '按环境筛选',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_application_env_group` (`application_id`, `environment`, `group_code`, `deleted_at`),
  KEY `idx_executor_group_application_id` (`application_id`),
  KEY `idx_executor_group_status` (`status`),
  KEY `idx_executor_group_environment` (`environment`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行器分组表';

-- ---------------------------------------------------------------
-- exe_executor_node  执行器节点表   [DB-05]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_executor_node` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `node_code` VARCHAR(100) NOT NULL COMMENT '逻辑节点编码',
  `instance_id` VARCHAR(100) NOT NULL COMMENT '运行实例唯一标识',
  `executor_group_id` BIGINT NOT NULL COMMENT '所属执行器分组 ID',
  `application_id` BIGINT NOT NULL COMMENT '所属应用 ID',
  `node_name` VARCHAR(150) NOT NULL COMMENT '节点名称',
  `hostname` VARCHAR(255) NULL COMMENT '主机名称',
  `ip_address` VARCHAR(64) NULL COMMENT '节点 IP 地址',
  `port` INT NULL COMMENT '节点通信端口',
  `deployment_type` VARCHAR(32) NOT NULL DEFAULT 'CONTAINER' COMMENT '部署类型',
  `environment` VARCHAR(32) NOT NULL COMMENT '部署环境',
  `region` VARCHAR(64) NULL COMMENT '所属区域',
  `zone` VARCHAR(64) NULL COMMENT '可用区',
  `executor_version` VARCHAR(64) NULL COMMENT '执行器版本',
  `runtime_version` VARCHAR(64) NULL COMMENT '运行时版本',
  `protocol_version` VARCHAR(32) NULL COMMENT '通信协议版本',
  `status` TINYINT NOT NULL DEFAULT 0 COMMENT '节点管理状态',
  `health_status` TINYINT NOT NULL DEFAULT 0 COMMENT '节点健康状态',
  `weight` INT NOT NULL DEFAULT 100 COMMENT '调度权重',
  `max_concurrency` INT NOT NULL DEFAULT 10 COMMENT '节点最大并发数',
  `current_concurrency` INT NOT NULL DEFAULT 0 COMMENT '当前执行数量快照',
  `cpu_usage` DECIMAL(5,2) NULL COMMENT 'CPU 使用率快照',
  `memory_usage` DECIMAL(5,2) NULL COMMENT '内存使用率快照',
  `last_heartbeat_at` DATETIME(3) NULL COMMENT '最后一次心跳时间快照',
  `registered_at` DATETIME(3) NULL COMMENT '最近注册时间',
  `last_online_at` DATETIME(3) NULL COMMENT '最近上线时间',
  `last_offline_at` DATETIME(3) NULL COMMENT '最近下线时间',
  `lease_version` BIGINT NOT NULL DEFAULT 0 COMMENT '节点租约代际版本',
  `lease_expires_at` DATETIME(3) NULL COMMENT '租约过期时间快照',
  `last_status_changed_at` DATETIME(3) NULL COMMENT '最近状态变化时间',
  `metadata_json` JSON NULL COMMENT '节点扩展信息',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间；NULL=未删除，同时参与唯一约束',
  `uk_instance_id` UNIQUE NULL COMMENT '运行实例唯一（含逻辑删除）',
  `uk_group_node_code` UNIQUE NULL COMMENT '分组内逻辑节点唯一（含逻辑删除）',
  `idx_application_id` NORMAL NULL COMMENT '按应用查询',
  `idx_group_status` NORMAL NULL COMMENT '查询分组在线节点',
  `idx_status_heartbeat` NORMAL NULL COMMENT '状态巡检（失联扫描）',
  `idx_environment` NORMAL NULL COMMENT '环境筛选',
  `idx_last_online_at` NORMAL NULL COMMENT '最近上线查询',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_instance_id` (`instance_id`, `deleted_at`),
  UNIQUE KEY `uk_group_node_code` (`executor_group_id`, `node_code`, `deleted_at`),
  KEY `idx_executor_node_application_id` (`application_id`),
  KEY `idx_group_status` (`executor_group_id`, `status`),
  KEY `idx_status_heartbeat` (`status`, `last_heartbeat_at`),
  KEY `idx_executor_node_environment` (`environment`),
  KEY `idx_last_online_at` (`last_online_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行器节点表';

-- ---------------------------------------------------------------
-- exe_executor_node_label  执行器节点标签表   [DB-05]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_executor_node_label` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `executor_node_id` BIGINT NOT NULL COMMENT '执行器节点 ID',
  `label_key` VARCHAR(100) NOT NULL COMMENT '标签键',
  `label_value` VARCHAR(255) NOT NULL COMMENT '标签值',
  `label_type` VARCHAR(32) NOT NULL DEFAULT 'STRING' COMMENT '标签类型',
  `is_schedulable` TINYINT NOT NULL DEFAULT 1 COMMENT '是否参与调度筛选',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `uk_node_label` UNIQUE NULL COMMENT '防止重复标签',
  `idx_label_lookup` NORMAL NULL COMMENT '按标签筛选节点',
  `idx_executor_node_id` NORMAL NULL COMMENT '查询节点标签',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_node_label` (`executor_node_id`, `label_key`, `label_value`),
  KEY `idx_label_lookup` (`label_key`, `label_value`),
  KEY `idx_executor_node_id` (`executor_node_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行器节点标签表';

-- ---------------------------------------------------------------
-- exe_executor_node_event  执行器节点事件表   [DB-05]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `exe_executor_node_event` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `event_id` VARCHAR(64) NOT NULL COMMENT '事件唯一标识',
  `executor_node_id` BIGINT NULL COMMENT '执行器节点 ID',
  `node_code` VARCHAR(100) NOT NULL COMMENT '逻辑节点编码快照',
  `instance_id` VARCHAR(100) NULL COMMENT '运行实例 ID',
  `executor_group_id` BIGINT NULL COMMENT '执行器分组 ID',
  `event_type` VARCHAR(64) NOT NULL COMMENT '事件类型',
  `previous_status` TINYINT NULL COMMENT '变化前状态',
  `current_status` TINYINT NULL COMMENT '变化后状态',
  `lease_version` BIGINT NULL COMMENT '事件对应租约代际',
  `event_source` VARCHAR(32) NOT NULL DEFAULT 'SYSTEM' COMMENT '事件来源',
  `event_message` VARCHAR(1000) NULL COMMENT '事件说明',
  `event_data` JSON NULL COMMENT '事件扩展数据',
  `occurred_at` DATETIME(3) NOT NULL COMMENT '事件发生时间',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '入库时间',
  `uk_event_id` UNIQUE NULL COMMENT '事件唯一',
  `idx_node_occurred_at` NORMAL NULL COMMENT '节点事件时间线',
  `idx_group_occurred_at` NORMAL NULL COMMENT '分组事件查询',
  `idx_event_type_time` NORMAL NULL COMMENT '按事件类型统计',
  `idx_instance_id` NORMAL NULL COMMENT '按运行实例排查',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_executor_node_event_event_id` (`event_id`),
  KEY `idx_node_occurred_at` (`executor_node_id`, `occurred_at`),
  KEY `idx_group_occurred_at` (`executor_group_id`, `occurred_at`),
  KEY `idx_executor_node_event_event_type_time` (`event_type`, `occurred_at`),
  KEY `idx_instance_id` (`instance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='执行器节点事件表';
