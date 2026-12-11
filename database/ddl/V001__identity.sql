-- ============================================================
-- DJMP  用户权限与应用管理（DB-02）
-- 来源：DJMP-DB-09 V2.0（自动生成，请勿手工修改）
-- 主键方案：数据库号段模式（DEC-04 APPROVED）
-- 注意：MySQL 版本约束待 DEC-09 冻结后验证
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- sys_user  用户表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_user` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `username` VARCHAR(64) NOT NULL COMMENT '登录用户名',
  `password_hash` VARCHAR(255) NOT NULL COMMENT '密码哈希',
  `display_name` VARCHAR(100) NOT NULL COMMENT '显示名称',
  `email` VARCHAR(128) NULL COMMENT '邮箱',
  `phone` VARCHAR(32) NULL COMMENT '手机号',
  `user_status` VARCHAR(32) NOT NULL COMMENT '用户状态',
  `failed_login_count` INT NOT NULL COMMENT '连续登录失败次数',
  `locked_until` DATETIME(3) NULL COMMENT '锁定截止时间',
  `last_login_at` DATETIME(3) NULL COMMENT '最后登录时间',
  `password_changed_at` DATETIME(3) NULL COMMENT '密码修改时间',
  `session_version` INT NOT NULL COMMENT '会话版本，改密/停用时递增以强制失效',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_user_status` (`user_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';

-- ---------------------------------------------------------------
-- sys_role  角色表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_role` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `role_code` VARCHAR(64) NOT NULL COMMENT '角色编码',
  `role_name` VARCHAR(100) NOT NULL COMMENT '角色名称',
  `role_description` VARCHAR(255) NULL COMMENT '描述',
  `role_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / DISABLED',
  `built_in` TINYINT NOT NULL COMMENT '是否内置角色',
  `data_scope` VARCHAR(32) NOT NULL COMMENT 'ALL / APP / SELF / CUSTOM',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色表';

-- ---------------------------------------------------------------
-- sys_permission  权限资源表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_permission` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `permission_code` VARCHAR(128) NOT NULL COMMENT '权限编码',
  `permission_name` VARCHAR(100) NOT NULL COMMENT '权限名称',
  `permission_type` VARCHAR(32) NOT NULL COMMENT 'MENU / PAGE / ACTION / API',
  `parent_id` BIGINT NULL COMMENT '父权限',
  `resource_path` VARCHAR(255) NULL COMMENT '前端路由或 API 路径',
  `http_method` VARCHAR(16) NULL COMMENT 'HTTP 方法',
  `permission_description` VARCHAR(255) NULL COMMENT '描述',
  `permission_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / DISABLED',
  `sort_order` INT NOT NULL COMMENT '排序',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `id` BIGINT NOT NULL COMMENT '主键',
  `role_id` BIGINT NOT NULL COMMENT '角色 ID',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_permission_code` (`permission_code`),
  KEY `idx_permission_parent` (`parent_id`),
  KEY `idx_permission_role` (`role_id`),
  KEY `idx_permission_app` (`app_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='权限资源表';

-- ---------------------------------------------------------------
-- sys_user_role  用户角色关联表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_user_role` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `user_id` BIGINT NOT NULL COMMENT '用户 ID',
  `role_id` BIGINT NOT NULL COMMENT '角色 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '授权时间',
  `created_by` BIGINT NULL COMMENT '授权人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_role` (`user_id`, `role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户角色关联表';

-- ---------------------------------------------------------------
-- sys_role_permission  角色权限关联表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_role_permission` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `role_id` BIGINT NOT NULL COMMENT '角色 ID',
  `permission_id` BIGINT NOT NULL COMMENT '权限 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_permission` (`role_id`, `permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色权限关联表';

-- ---------------------------------------------------------------
-- sys_login_record  登录记录表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_login_record` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `user_id` BIGINT NULL COMMENT '用户 ID（失败时可能为空）',
  `username_snapshot` VARCHAR(64) NOT NULL COMMENT '登录用户名快照',
  `login_result` VARCHAR(32) NOT NULL COMMENT 'SUCCESS / FAILURE',
  `failure_reason` VARCHAR(128) NULL COMMENT '失败原因编码',
  `client_ip` VARCHAR(64) NULL COMMENT '客户端 IP',
  `user_agent` VARCHAR(512) NULL COMMENT '客户端信息',
  `login_at` DATETIME(3) NOT NULL COMMENT '登录时间',
  PRIMARY KEY (`id`),
  KEY `idx_login_user_time` (`user_id`, `login_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='登录记录表';

-- ---------------------------------------------------------------
-- app_application  应用表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `app_application` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_code` VARCHAR(64) NOT NULL COMMENT '应用编码',
  `app_name` VARCHAR(128) NOT NULL COMMENT '应用名称',
  `app_description` VARCHAR(512) NULL COMMENT '描述',
  `owner_user_id` BIGINT NULL COMMENT '负责人',
  `environment` VARCHAR(32) NOT NULL COMMENT 'DEV / TEST / STAGING / PROD',
  `app_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / DISABLED',
  `timezone` VARCHAR(64) NOT NULL COMMENT '应用默认时区',
  `config_json` JSON NULL COMMENT '扩展配置',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_app_code` (`app_code`, `deleted_at`),
  KEY `idx_app_status` (`app_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='应用表';

-- ---------------------------------------------------------------
-- app_credential  应用访问凭证表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `app_credential` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `credential_name` VARCHAR(100) NOT NULL COMMENT '凭证名称',
  `credential_type` VARCHAR(32) NOT NULL COMMENT 'PRODUCER / CONSUMER / EXECUTOR / ADMIN',
  `access_key_id` VARCHAR(128) NOT NULL COMMENT '公共标识',
  `secret_hash` VARCHAR(255) NOT NULL COMMENT '密钥散列',
  `secret_ciphertext` TEXT NULL COMMENT '需可恢复时的信封加密密文',
  `key_version` INT NOT NULL COMMENT '密钥版本',
  `credential_status` VARCHAR(32) NOT NULL COMMENT 'ACTIVE / REVOKED / EXPIRED',
  `expires_at` DATETIME(3) NULL COMMENT '过期时间',
  `last_used_at` DATETIME(3) NULL COMMENT '最后使用时间',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_access_key_id` (`access_key_id`, `deleted_at`),
  KEY `idx_credential_app_status` (`app_id`, `credential_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='应用访问凭证表';

-- ---------------------------------------------------------------
-- app_config  应用配置表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `app_config` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `config_key` VARCHAR(128) NOT NULL COMMENT '配置键',
  `config_value` JSON NOT NULL COMMENT '配置内容',
  `config_version` INT NOT NULL COMMENT '配置版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_app_config_key` (`app_id`, `config_key`, `deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='应用配置表';

-- ---------------------------------------------------------------
-- sys_config  平台级系统参数表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_config` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `config_key` VARCHAR(128) NOT NULL COMMENT '参数键（全局唯一）',
  `config_value` TEXT NULL COMMENT '参数值（加密类存密文）',
  `config_type` VARCHAR(32) NOT NULL COMMENT 'STRING / NUMBER / BOOLEAN / JSON / SECRET',
  `config_group` VARCHAR(64) NOT NULL COMMENT '参数分组',
  `config_name` VARCHAR(128) NOT NULL COMMENT '参数名称',
  `config_description` VARCHAR(512) NULL COMMENT '说明',
  `default_value` TEXT NULL COMMENT '默认值',
  `validation_rule` VARCHAR(512) NULL COMMENT '校验规则（正则或范围表达式）',
  `min_value` DECIMAL(20,4) NULL COMMENT '数值下限',
  `max_value` DECIMAL(20,4) NULL COMMENT '数值上限',
  `effective_mode` VARCHAR(32) NOT NULL COMMENT 'RUNTIME / RESTART',
  `sensitive` TINYINT NOT NULL COMMENT '是否敏感（值为密文，展示脱敏）',
  `config_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / DISABLED',
  `config_version` INT NOT NULL COMMENT '配置版本（每次变更 +1）',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  `id` BIGINT NOT NULL COMMENT '主键',
  `config_key` VARCHAR(128) NOT NULL COMMENT '参数键',
  `old_version` INT NULL COMMENT '旧版本',
  `new_version` INT NOT NULL COMMENT '新版本',
  `old_value` TEXT NULL COMMENT '旧值（敏感脱敏）',
  `new_value` TEXT NULL COMMENT '新值（敏感脱敏）',
  `change_reason` VARCHAR(512) NULL COMMENT '变更原因',
  `operator_id` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '变更时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_config_key` (`config_key`),
  KEY `idx_config_group_status` (`config_group`, `config_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='平台级系统参数表';


-- ---------------------------------------------------------------
-- sys_retention_policy  数据保留策略表   [DB-02]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_retention_policy` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `policy_code` VARCHAR(64) NOT NULL COMMENT '策略编码',
  `policy_name` VARCHAR(128) NOT NULL COMMENT '策略名称',
  `data_type` VARCHAR(64) NOT NULL COMMENT '数据域（见 16.2）',
  `retention_days` INT NOT NULL COMMENT '在线保留天数',
  `archive_enabled` TINYINT NOT NULL COMMENT '是否归档',
  `archive_after_days` INT NULL COMMENT '归档触发天数',
  `archive_target` VARCHAR(255) NULL COMMENT '归档目标（表名或对象存储前缀）',
  `archive_retention_days` INT NULL COMMENT '归档保留天数',
  `cleanup_enabled` TINYINT NOT NULL COMMENT '是否清理过期数据',
  `cleanup_batch_size` INT NOT NULL COMMENT '单批清理量（限速）',
  `cleanup_window` VARCHAR(64) NULL COMMENT '允许清理时间窗（如 02:00-05:00）',
  `min_retention_days` INT NOT NULL COMMENT '下限保护（不得配置低于此值）',
  `policy_status` VARCHAR(32) NOT NULL COMMENT 'ENABLED / DISABLED',
  `version` INT NOT NULL COMMENT '乐观锁版本',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  `created_by` BIGINT NULL COMMENT '创建人',
  `updated_by` BIGINT NULL COMMENT '更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_retention_policy` (`data_type`),
  KEY `idx_retention_status` (`policy_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='数据保留策略表';

-- ---------------------------------------------------------------
-- sys_role_app_scope  角色应用范围表   [DB-02 §6.1]
-- 支撑 data_scope = APP / CUSTOM 的数据权限落地，避免把应用集合塞进 JSON
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_role_app_scope` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `role_id` BIGINT NOT NULL COMMENT '角色 ID',
  `app_id` BIGINT NOT NULL COMMENT '应用 ID',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_app` (`role_id`, `app_id`),
  KEY `idx_scope_app` (`app_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色应用范围表';

-- ---------------------------------------------------------------
-- sys_config_history  配置变更历史表   [DB-02 §14.3]
-- 追加型历史表：回滚是一次新变更，不删除历史行
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_config_history` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `config_key` VARCHAR(128) NOT NULL COMMENT '参数键',
  `old_version` INT NULL COMMENT '旧版本',
  `new_version` INT NOT NULL COMMENT '新版本',
  `old_value` TEXT NULL COMMENT '旧值（敏感脱敏）',
  `new_value` TEXT NULL COMMENT '新值（敏感脱敏）',
  `change_reason` VARCHAR(512) NULL COMMENT '变更原因',
  `operator_id` BIGINT NULL COMMENT '操作人',
  `created_at` DATETIME(3) NOT NULL COMMENT '变更时间',
  PRIMARY KEY (`id`),
  KEY `idx_config_history` (`config_key`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='配置变更历史表';

-- ---------------------------------------------------------------
-- sys_dictionary_type  字典分类表   [DB-02 §15.2]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_dictionary_type` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `type_code` VARCHAR(64) NOT NULL COMMENT '分类编码',
  `type_name` VARCHAR(128) NOT NULL COMMENT '分类名称',
  `type_description` VARCHAR(512) NULL COMMENT '说明',
  `system_builtin` TINYINT NOT NULL DEFAULT 0 COMMENT '是否系统内置（不可删除）',
  `type_status` VARCHAR(32) NOT NULL DEFAULT 'ENABLED' COMMENT 'ENABLED / DISABLED',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dict_type` (`type_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='字典分类表';

-- ---------------------------------------------------------------
-- sys_dictionary_item  字典项表   [DB-02 §15.3]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_dictionary_item` (
  `id` BIGINT NOT NULL COMMENT '主键',
  `type_code` VARCHAR(64) NOT NULL COMMENT '所属分类编码',
  `dict_code` VARCHAR(64) NOT NULL COMMENT '字典项编码（存储值）',
  `dict_name` VARCHAR(128) NOT NULL COMMENT '展示名称',
  `dict_value` VARCHAR(255) NULL COMMENT '扩展值（如颜色、图标、路由）',
  `parent_code` VARCHAR(64) NULL COMMENT '父项编码（层级）',
  `sort_order` INT NOT NULL DEFAULT 0 COMMENT '排序',
  `dict_status` VARCHAR(32) NOT NULL DEFAULT 'ENABLED' COMMENT 'ENABLED / DISABLED',
  `created_at` DATETIME(3) NOT NULL COMMENT '创建时间',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_dict_item` (`type_code`, `dict_code`),
  KEY `idx_dict_item_parent` (`type_code`, `parent_code`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='字典项表';
