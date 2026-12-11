-- ============================================================
-- DJMP  消息消费组与消费记录（DB-06）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- msg_topic  消息主题表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_topic` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `topic_code` VARCHAR(150) NOT NULL COMMENT '逻辑主题编码',
  `topic_name` VARCHAR(150) NOT NULL COMMENT '主题名称',
  `application_id` BIGINT NOT NULL COMMENT '所属应用 ID',
  `broker_type` VARCHAR(32) NOT NULL COMMENT 'Broker 类型',
  `physical_topic` VARCHAR(255) NULL COMMENT '物理主题名称',
  `message_type` VARCHAR(64) NOT NULL DEFAULT 'EVENT' COMMENT '消息类型',
  `serialization_type` VARCHAR(32) NOT NULL DEFAULT 'JSON' COMMENT '序列化类型',
  `schema_version` VARCHAR(32) NULL COMMENT '消息结构版本',
  `partition_strategy` VARCHAR(32) NOT NULL DEFAULT 'KEY_HASH' COMMENT '分区策略',
  `retention_seconds` BIGINT NULL COMMENT 'Broker 消息保留时间建议值',
  `max_message_bytes` INT NOT NULL DEFAULT 1048576 COMMENT '最大消息大小',
  `status` VARCHAR(16) NOT NULL DEFAULT 'ENABLED' COMMENT '主题状态（见 §7.5）',
  `description` VARCHAR(500) NULL COMMENT '主题描述',
  `config_json` JSON NULL COMMENT '扩展配置',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间；NULL=未删除',
  `uk_application_topic` UNIQUE NULL COMMENT '应用内主题编码唯一（含逻辑删除）',
  `idx_status` NORMAL NULL COMMENT '按状态查询',
  `idx_message_type` NORMAL NULL COMMENT '按消息类型筛选',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_application_topic` (`application_id`, `topic_code`, `deleted_at`),
  KEY `idx_topic_status` (`status`),
  KEY `idx_message_type` (`message_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息主题表';

-- ---------------------------------------------------------------
-- msg_consumer_group  消费组表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_consumer_group` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `group_code` VARCHAR(150) NOT NULL COMMENT '消费组编码',
  `group_name` VARCHAR(150) NOT NULL COMMENT '消费组名称',
  `application_id` BIGINT NOT NULL COMMENT '所属应用 ID',
  `consumer_type` VARCHAR(32) NOT NULL DEFAULT 'PUSH' COMMENT '消费模式',
  `ack_mode` VARCHAR(32) NOT NULL DEFAULT 'MANUAL' COMMENT 'ACK 模式',
  `delivery_mode` VARCHAR(32) NOT NULL DEFAULT 'AT_LEAST_ONCE' COMMENT '投递语义',
  `max_concurrency` INT NOT NULL DEFAULT 10 COMMENT '最大消费并发',
  `max_inflight` INT NOT NULL DEFAULT 100 COMMENT '最大未完成消息数',
  `consume_timeout_seconds` INT NOT NULL DEFAULT 60 COMMENT '消费处理超时',
  `rebalance_strategy` VARCHAR(32) NOT NULL DEFAULT 'COOPERATIVE' COMMENT '消费者协调策略',
  `offset_reset_policy` VARCHAR(32) NOT NULL DEFAULT 'LATEST' COMMENT '初始消费位置策略',
  `status` VARCHAR(16) NOT NULL DEFAULT 'ENABLED' COMMENT '消费组状态（见 §8.6）',
  `description` VARCHAR(500) NULL COMMENT '消费组描述',
  `config_json` JSON NULL COMMENT '扩展配置',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间',
  `uk_application_group` UNIQUE NULL COMMENT '应用内消费组唯一（含逻辑删除）',
  `idx_status` NORMAL NULL COMMENT '状态查询',
  `idx_consumer_type` NORMAL NULL COMMENT '消费模式查询',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_application_group` (`application_id`, `group_code`, `deleted_at`),
  KEY `idx_consumer_group_status` (`status`),
  KEY `idx_consumer_type` (`consumer_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消费组表';

-- ---------------------------------------------------------------
-- msg_subscription  消费订阅关系表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_subscription` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `topic_id` BIGINT NOT NULL COMMENT '消息主题 ID',
  `consumer_group_id` BIGINT NOT NULL COMMENT '消费组 ID',
  `subscription_mode` VARCHAR(32) NOT NULL DEFAULT 'FULL' COMMENT '订阅模式',
  `filter_expression` VARCHAR(1000) NULL COMMENT '消息过滤表达式',
  `priority` INT NOT NULL DEFAULT 100 COMMENT '订阅优先级',
  `status` VARCHAR(16) NOT NULL DEFAULT 'ENABLED' COMMENT '订阅状态（见 §9.6）',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `deleted_at` DATETIME(6) NULL COMMENT '逻辑删除时间',
  `uk_topic_group` UNIQUE NULL COMMENT '主题与消费组只存在一条有效订阅',
  `idx_consumer_group` NORMAL NULL COMMENT '查询消费组订阅',
  `idx_topic` NORMAL NULL COMMENT '查询主题订阅',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_topic_group` (`topic_id`, `consumer_group_id`, `deleted_at`),
  KEY `idx_consumer_group` (`consumer_group_id`, `status`),
  KEY `idx_topic` (`topic_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消费订阅关系表';

-- ---------------------------------------------------------------
-- msg_publish_record  消息发布记录表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_publish_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `message_id` VARCHAR(64) NOT NULL COMMENT '平台消息唯一 ID',
  `idempotency_key` VARCHAR(128) NULL COMMENT '生产幂等键',
  `topic_id` BIGINT NOT NULL COMMENT '逻辑主题 ID',
  `application_id` BIGINT NOT NULL COMMENT '生产者应用 ID',
  `message_key` VARCHAR(255) NULL COMMENT '业务消息 Key',
  `message_type` VARCHAR(64) NOT NULL DEFAULT 'EVENT' COMMENT '消息类型',
  `schema_version` VARCHAR(32) NULL COMMENT '消息结构版本',
  `payload_digest` VARCHAR(128) NULL COMMENT 'Payload 摘要',
  `payload_size` BIGINT NULL COMMENT 'Payload 字节大小',
  `payload_reference` VARCHAR(1000) NULL COMMENT 'Payload 外部存储引用',
  `broker_type` VARCHAR(32) NOT NULL COMMENT 'Broker 类型',
  `broker_message_id` VARCHAR(255) NULL COMMENT 'Broker 消息 ID',
  `broker_partition` VARCHAR(100) NULL COMMENT 'Broker 分区标识',
  `broker_offset` VARCHAR(100) NULL COMMENT 'Broker Offset',
  `publish_status` VARCHAR(16) NOT NULL DEFAULT 'PENDING' COMMENT '发布状态（与全库统一为字符串枚举）',
  `publish_attempts` INT NOT NULL DEFAULT 0 COMMENT '发布尝试次数',
  `published_at` DATETIME(3) NULL COMMENT '发布成功时间',
  `last_error_code` VARCHAR(100) NULL COMMENT '最近错误码',
  `last_error_message` VARCHAR(1000) NULL COMMENT '最近错误信息',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `uk_message_id` UNIQUE NULL COMMENT '平台消息唯一',
  `uk_topic_idempotency` UNIQUE NULL COMMENT '主题内生产幂等',
  `idx_topic_created` NORMAL NULL COMMENT '主题消息查询',
  `idx_publish_status` NORMAL NULL COMMENT '待发布及失败记录查询',
  `idx_broker_message` NORMAL NULL COMMENT 'Broker 消息追踪',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_message_id` (`message_id`),
  UNIQUE KEY `uk_topic_idempotency` (`topic_id`, `idempotency_key`),
  KEY `idx_publish_topic_created` (`topic_id`, `created_at`),
  KEY `idx_publish_status` (`publish_status`, `created_at`),
  KEY `idx_broker_message` (`broker_type`, `broker_message_id`),
  KEY `idx_publish_application` (`application_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息发布记录表';

-- ---------------------------------------------------------------
-- msg_consumer_offset  消费进度表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_consumer_offset` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `topic_id` BIGINT NOT NULL COMMENT '逻辑主题 ID',
  `consumer_group_id` BIGINT NOT NULL COMMENT '消费组 ID',
  `broker_type` VARCHAR(32) NOT NULL COMMENT 'Broker 类型',
  `broker_partition` VARCHAR(100) NOT NULL COMMENT '分片标识',
  `committed_offset` VARCHAR(100) NULL COMMENT 'Broker 已提交 Offset 快照',
  `last_consumed_offset` VARCHAR(100) NULL COMMENT '最近消费 Offset 快照',
  `offset_metadata` JSON NULL COMMENT 'Broker Offset 扩展信息',
  `snapshot_at` DATETIME(3) NULL COMMENT '最近快照时间',
  `consumer_instance_id` VARCHAR(100) NULL COMMENT '最近处理该分片的实例',
  `assignment_epoch` BIGINT NOT NULL DEFAULT 0 COMMENT '消费分配代际',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `uk_group_topic_partition` UNIQUE NULL COMMENT '每个消费组分片一条进度记录',
  `idx_topic_group` NORMAL NULL COMMENT '按主题和消费组查询',
  `idx_snapshot_at` NORMAL NULL COMMENT '过期快照检测',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_group_topic_partition` (`consumer_group_id`, `topic_id`, `broker_partition`),
  KEY `idx_topic_group` (`topic_id`, `consumer_group_id`),
  KEY `idx_snapshot_at` (`snapshot_at`),
  KEY `idx_offset_consumer_instance` (`consumer_instance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消费进度表';

-- ---------------------------------------------------------------
-- msg_consume_record  消息消费记录表   [DB-06]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `msg_consume_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `consume_record_no` VARCHAR(64) NOT NULL COMMENT '消费记录业务编号（对外可读，与主键解耦）',
  `message_id` VARCHAR(64) NOT NULL COMMENT '平台消息 ID',
  `consumer_group_id` BIGINT NOT NULL COMMENT '消费组 ID',
  `topic_id` BIGINT NOT NULL COMMENT '逻辑主题 ID',
  `consumer_instance_id` VARCHAR(100) NULL COMMENT '消费者实例 ID',
  `executor_node_id` BIGINT NULL COMMENT '执行器节点 ID（对应 exe_executor_node.id）',
  `broker_partition` VARCHAR(100) NULL COMMENT 'Broker 分片',
  `broker_offset` VARCHAR(100) NULL COMMENT 'Broker Offset',
  `idempotency_key` VARCHAR(128) NOT NULL COMMENT '消费幂等键',
  `consume_status` VARCHAR(16) NOT NULL DEFAULT 'PENDING' COMMENT '消费状态（与全库统一为字符串枚举）',
  `consume_attempt` INT NOT NULL DEFAULT 1 COMMENT '当前消费尝试次数',
  `started_at` DATETIME(3) NULL COMMENT '开始处理时间',
  `completed_at` DATETIME(3) NULL COMMENT '完成时间',
  `duration_ms` BIGINT NULL COMMENT '消费耗时',
  `ack_status` VARCHAR(16) NOT NULL DEFAULT 'NOT_ACKED' COMMENT 'ACK 状态（与全库统一为字符串枚举）',
  `acknowledged_at` DATETIME(3) NULL COMMENT 'ACK 时间',
  `error_code` VARCHAR(100) NULL COMMENT '错误码',
  `error_message` VARCHAR(1000) NULL COMMENT '错误信息',
  `result_digest` VARCHAR(128) NULL COMMENT '处理结果摘要',
  `trace_id` VARCHAR(100) NULL COMMENT '链路追踪 ID',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `uk_group_message` UNIQUE NULL COMMENT '消费幂等（**核心防线**）',
  `uk_consume_record_no` UNIQUE NULL COMMENT '消费记录业务编号唯一',
  `idx_group_status_created` NORMAL NULL COMMENT '查询消费状态',
  `idx_topic_created` NORMAL NULL COMMENT '按主题查询',
  `idx_instance_status` NORMAL NULL COMMENT '节点消费排查',
  `idx_trace_id` NORMAL NULL COMMENT '链路追踪',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_group_message` (`consumer_group_id`, `message_id`),
  UNIQUE KEY `uk_consume_record_no` (`consume_record_no`),
  KEY `idx_group_status_created` (`consumer_group_id`, `consume_status`, `created_at`),
  KEY `idx_consume_topic_created` (`topic_id`, `created_at`),
  KEY `idx_instance_status` (`consumer_instance_id`, `consume_status`),
  KEY `idx_consume_trace_id` (`trace_id`),
  KEY `idx_consume_executor_node` (`executor_node_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息消费记录表';
