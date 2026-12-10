# DJMP-DB-09 ER 图、索引、初始化 SQL 与数据字典

## 1. 文档基本信息

| 属性 | 内容 |
|---|---|
| 文档编号 | DJMP-DB-09 |
| 文档名称 | ER 图、索引、初始化 SQL 与数据字典 |
| 项目名称 | 分布式任务调度与消息处理平台 |
| 项目标识 | DJMP |
| 文档版本 | V1.0 |
| 文档批次 | Batch 04：数据库详细设计 |
| 文档状态 | Draft（待技术评审） |
| 创建日期 | 2026-12-10 |
| 更新时间 | 2026-12-10 |
| 负责人 | TBD（待指定） |
| 适用范围 | 全局 ER、索引总表、建表 DDL、数据字典 |
| 上级文档 | [DJMP-DB-01](./01-数据库总体设计与规范.md) |
| 关联文档 | DJMP-DB-02～DB-08、DJMP-ARCH-06 |

## 2. 逻辑表名与物理表名映射

[ARCH-06](../02-系统架构设计/06-数据架构与数据流设计.md) 使用逻辑表名（按领域直译），本批次按模块前缀聚合为物理表名。两者指同一张表，**物理表名是唯一实现依据**。

| 逻辑表名（ARCH-06） | 物理表名（DB 系列） | 变更理由 |
|---|---|---|
| job_definition | job_definition | 不变 |
| job_version | job_version | 不变 |
| job_parameter | job_parameter | 不变 |
| job_schedule | sch_schedule | 归属 scheduler 域，前缀对齐（ADR-009 收口） |
| schedule_cursor | 合并进 sch_schedule | 单表归属，无需游标分表 |
| job_trigger | sch_trigger_record | 触发属调度域 |
| job_execution | exe_execution | 执行域独立前缀 |
| job_execution_attempt | exe_execution_attempt | 同上 |
| job_execution_event | exe_execution_event | 同上 |
| job_execution_lease（ARCH-06 逻辑名） | 内嵌于 exe_execution_attempt 的 lease_version / lease_expire_at / heartbeat_at | 六表结构收口；高频续租可用 Redis 缓冲，需评审 |
| job_dispatch_record（ARCH-06 逻辑名） | 内嵌 exe_execution.claim_deadline_at + exe_execution_event | 分发超时恢复由 `claim_deadline_at` 扫描承担 |
| （新增） | evt_outbox_event | 事务 Outbox（平台级共享，DB-04 §10.5） |
| executor_group | exe_executor_group | 统一 `exe_` 前缀 |
| executor_instance | exe_executor_node | 改名：与运行实例 instance_id 区分 |
| executor_capability | exe_executor_node_label | 改名：调度能力即标签 |
| executor_heartbeat_history | exe_executor_node_event | 语义替换：不存高频心跳，改存生命周期事件 |
| msg_topic | msg_topic | 不变 |
| （新增） | msg_subscription | 订阅关系独立建模 |
| msg_consumer_group | msg_consumer_group | 不变 |
| msg_production_record | msg_publish_record | 改名：对齐「发布事实」，并统一 ID 语义 |
| msg_consume_record | msg_consume_record | 不变 |
| msg_consume_attempt | 移除（由 DB-07 记录尝试历史） | 避免消费结果表膨胀为流水 |
| retry_policy | retry_policy | 三域共用策略表（去 recovery_ 前缀） |
| retry_record | exe_retry_record + msg_retry_record | 按域拆表：主键、状态机、保留期不同 |
| dead_letter | msg_dead_letter | 死信仅属消息域；任务侧超限走 Execution 终态 |
| recovery_operation | retry_operation_record + dead_letter_operation_record | 按操作对象拆表 |
| （新增） | cmp_compensation_record / _attempt / _event | 补偿主记录、尝试、事件三表 |
| alert_rule | mon_alert_rule | 归监控域 |
| alert_instance | mon_alert_record | 同上 |
| notification_record | mon_notification_record | 同上 |
| sys_login_record | sys_login_record | 登录审计（DB-02 §9） |
| sys_config | sys_config + sys_config_history | 平台级参数（Batch 04 纠偏已补） |
| sys_dictionary | sys_dictionary_type + sys_dictionary_item | 分类 + 字典项两级（纠偏已补） |
| sys_audit_log | sys_audit_log | 归审计，语义明确 |
| sys_retention_policy | sys_retention_policy | 按数据域独立策略（纠偏已补） |
| （新增） | mon_metric_snapshot | 工作台聚合 |
| （新增） | mon_alert_event | 告警状态时间线 |
| （新增） | sys_audit_security_event | 安全事件 |
| （新增） | mon_alert_silence | 告警静默（DB-08 §8） |
| （新增） | mon_notification_channel | 通知渠道（DB-08 §9） |
| （新增） | 移除 → DB-04 `evt_outbox_event` | Outbox 落表于 DB-04 §10.5 |
| （新增） | msg_consumer_offset | 消费进度（单行 UPSERT，非采样追加） |
| （新增） | sys_role_app_scope | 数据权限 |

### 2.1 平台级系统管理表（Batch 04 纠偏已补齐）

三张平台级表已按用户核查意见补充到 [DJMP-DB-02](./02-用户权限与应用管理表.md) 第 13–16 节，不再是缺口。

| 表 | 用途 | 归属 | 位置 |
|---|---|---|---|
| `sys_config` | 平台级参数（调度/执行器/重试/消息/日志/告警/安全） | system | DB-02 第 14 节 |
| `sys_config_history` | 配置变更历史（配套表） | system | DB-02 第 14.3 节 |
| `sys_dictionary_type` | 字典分类 | system | DB-02 第 15.2 节 |
| `sys_dictionary_item` | 字典项（支持层级与排序） | system | DB-02 第 15.3 节 |
| `sys_retention_policy` | 数据保留策略（按数据域独立） | system | DB-02 第 16 节 |

`sys_config` 与 `app_config` 保持两个层级，不可互相替代：前者平台级、由平台管理员管理、无 `app_id`；后者应用级、由应用管理员管理、按 `app_id` 隔离。
## 3. 全局 ER 图

```mermaid
erDiagram
    app_application ||--o{ job_definition : owns
    app_application ||--o{ app_credential : has
    app_application ||--o{ app_config : has
    app_application ||--o{ exe_executor_group : owns
    app_application ||--o{ msg_topic : owns
    app_application ||--o{ sys_role_app_scope : scopes

    sys_dictionary_type ||--o{ sys_dictionary_item : contains
    sys_config ||--o{ sys_config_history : versions

    sys_user ||--o{ sys_user_role : granted
    sys_user ||--o{ sys_login_record : logs_in
    sys_role ||--o{ sys_user_role : contains
    sys_role ||--o{ sys_role_permission : has
    sys_permission ||--o{ sys_role_permission : in
    sys_role ||--o{ sys_role_app_scope : limits

    job_definition ||--o{ job_parameter : has
    job_definition ||--o{ job_version : versions
    job_definition ||--o{ sch_schedule : scheduled_by
    sch_schedule ||--o{ sch_schedule_version : versions
    sch_schedule ||--o{ sch_schedule_history : history
    sch_schedule ||--o{ sch_trigger_record : triggers
    job_definition ||--o{ sch_trigger_record : from

    sch_trigger_record ||--o{ exe_execution : creates
    exe_execution ||--o{ exe_execution_attempt : attempts
    exe_execution ||--o{ exe_execution_event : events
    exe_execution ||--o{ exe_execution_result : results
    exe_execution ||--o{ exe_execution_log : logs
    exe_execution_attempt }o--|| exe_executor_node : runs_on

    exe_executor_group ||--o{ exe_executor_node : contains
    exe_executor_node ||--o{ exe_executor_node_label : labels
    exe_executor_node ||--o{ exe_executor_node_event : events

    msg_consumer_group ||--o{ msg_subscription : subscribes
    msg_topic ||--o{ msg_publish_record : publishes
    msg_consumer_group ||--o{ msg_consume_record : consumes
    msg_consumer_group ||--o{ msg_subscription : subscribes
    msg_topic ||--o{ msg_subscription : subscribed_by
    msg_consumer_group ||--o{ msg_consumer_offset : tracks
    msg_publish_record ||--o{ msg_consume_record : traced

    exe_execution ||--o{ exe_retry_record : retries
    exe_retry_record }o--|| retry_policy : applies
    msg_consume_record ||--o{ msg_retry_record : retries
    msg_retry_record }o--|| retry_policy : applies
    msg_consume_record ||--o| msg_dead_letter : becomes
    msg_dead_letter ||--o{ dead_letter_operation_record : handled
    msg_retry_record ||--o{ retry_operation_record : operated
    cmp_compensation_record ||--o{ cmp_compensation_attempt : attempts
    cmp_compensation_record ||--o{ cmp_compensation_event : events
    exe_execution ||--o{ cmp_compensation_record : compensated_by
    msg_dead_letter ||--o{ cmp_compensation_record : compensated_by

    mon_alert_rule ||--o{ mon_alert_record : fires
    mon_alert_record ||--o{ mon_alert_event : timeline
    mon_alert_record ||--o{ mon_notification_record : notifies
mon_notification_channel ||--o{ mon_notification_record : via
mon_alert_rule ||--o{ mon_alert_silence : silences
```

说明：`job_definition` 与 `sch_schedule` 为 1:N（一个任务可多计划，见 DB-03 第 16 节待评审项）。若最终确定为 1:1，唯一约束需加 `uk_schedule_job(job_id)`。

`sys_audit_log` / `sys_audit_security_event` 不参与业务外键，按时间独立存证。

## 4. 完整性约束总表

### 4.1 唯一约束（防重核心）

| 表 | 约束名 | 字段 | 防的是什么 |
|---|---|---|---|
| sch_trigger_record | uk_trigger_dedupe | trigger_dedupe_key（统一非空） | 重复触发 |
| exe_execution_attempt | uk_attempt | execution_id, attempt_no | 重复尝试 |
| exe_execution_event | uk_event | event_id | 重复回报 |
| msg_publish_record | uk_message_id | message_id | 消息重复 |
| msg_publish_record | uk_topic_idempotency | topic_id, idem_uniq（生成列） | 生产幂等（NULL 陷阱已处理） |
| msg_consume_record | uk_group_message | consumer_group_id, message_id | 消费幂等（核心防线） |
| msg_subscription | uk_topic_group | topic_id, consumer_group_id, deleted_at | 重复订阅 |
| retry_policy | uk_policy_code | policy_code, version, deleted_at | 策略编码+版本唯一 |
| exe_retry_record | uk_retry_no_exec | retry_no | 重试编号唯一 |
| exe_retry_record | uk_exe_retry_dedup | execution_id, source_attempt_id, retry_sequence | 重复重试 |
| msg_retry_record | uk_retry_no_msg | retry_no | 重试编号唯一 |
| msg_retry_record | uk_msg_retry_dedup | consumer_group_id, message_id, retry_sequence | 重复重试 |
| msg_dead_letter | uk_dl_no | dead_letter_no | 死信编号唯一 |
| msg_dead_letter | uk_dl_msg_group | consumer_group_id, message_id | 同一消费组同一条消息只有一个当前死信 |
| cmp_compensation_record | uk_comp_no | compensation_no | 补偿编号唯一 |
| cmp_compensation_record | uk_comp_idem | application_id, idempotency_key | 补偿请求幂等 |
| cmp_compensation_attempt | uk_comp_attempt | compensation_id, attempt_no | 补偿尝试序号唯一 |
| cmp_compensation_event | uk_comp_event | event_id | 事件编号唯一 |
| retry_operation_record | uk_retry_op_no | operation_no | 操作编号唯一 |
| dead_letter_operation_record | uk_dl_op_no | operation_no | 操作编号唯一 |
| exe_executor_group | uk_application_env_group | application_id, environment, group_code, deleted_at | 分组编码作用域唯一 |
| exe_executor_node | uk_instance_id | instance_id, deleted_at | 重复实例 |
| exe_executor_node | uk_group_node_code | executor_group_id, node_code, deleted_at | 分组内逻辑节点唯一 |
| exe_executor_node_label | uk_node_label | executor_node_id, label_key, label_value | 重复标签 |
| job_definition | uk_app_job_code | app_id, job_code, deleted_at | 编码重复（含逻辑删除） |
| sch_schedule_version | uk_schedule_version | schedule_id, version_no | 版本重复（追加型，无逻辑删除） |
| job_version | uk_job_version | job_id, version_no | 版本重复（追加型，无逻辑删除） |
| mon_alert_rule | uk_rule_code | rule_code, deleted_at | 规则编码唯一 |
| mon_alert_record | uk_alert_no | alert_no | 告警编号唯一 |
| mon_alert_record | uk_active_fingerprint | active_fingerprint | 活跃告警防重（核心） |
| mon_alert_event | uk_alert_event_id | event_id | 事件防重 |
| mon_alert_silence | uk_silence_no | silence_no | 静默编号唯一 |
| mon_notification_channel | uk_channel_code | channel_code, deleted_at | 渠道编码唯一 |
| mon_notification_record | uk_notification_no | notification_no | 通知编号唯一 |
| mon_notification_record | uk_idempotency_key | idempotency_key | 投递防重 |
| sys_audit_log | uk_audit_no | audit_no | 审计编号唯一 |
| sys_audit_log | uk_audit_event_id | event_id | 审计事件防重 |
| sys_audit_security_event | uk_security_event_no | event_no | 安全事件编号唯一 |
| sys_audit_security_event | uk_security_event_id | event_id | 安全事件防重 |
| mon_metric_snapshot | uk_metric_bucket | app_id, metric_key, dimension_type, dimension_id, bucket_type, bucket_time | 快照重复 |

**无唯一约束的追加型事实表**（按保留期归档，不做逻辑删除，故不需要 `deleted_at`）：

| 表 | 说明 |
|---|---|
| `sys_login_record` | 登录审计，每次登录一行 |
| `sys_config_history` | 配置变更历史 |
| `exe_execution_event` | 执行事件（`uk_event` 仅防重复回报） |
| `msg_consume_record` 的尝试明细 | 由 `msg_retry_record` 承载 |
| `exe_retry_record` / `msg_retry_record` / `msg_dead_letter` | 事实表，追加为主 |
| `cmp_compensation_*` / `*_operation_record` | 补偿与运维审计，追加不删 |
| `sys_audit_log` / `sys_audit_security_event` | 审计存证，追加不删 |
| `mon_alert_event` / `mon_notification_record` | 告警事件与通知记录 |

### 4.2 NULL 破坏唯一约束的清单（必须处理）

MySQL 唯一索引中 NULL 互不相等，可空列会使约束失效。以下约束涉及可空列，**建表时必须改为 0 或 '' 非空默认值**：

| 约束 | 可空列 | 处理 |
|---|---|---|
| uk_trigger_dedupe | 无（统一非空 dedupe_key） | 已按 DB-04 5.5 改为统一非空键 |
| uk_execution_idempotency | idempotency_key | 生成列 idem_uniq 或哨兵值（DB-04 14 节方案 B） |
| uk_prod_idem | idempotency_key | 为空时填 message_id，或改为 NOT NULL DEFAULT '' |
| uk_dl_source | execution_id, consume_record_id | 二选一用 0 填充，并加 chk 约束校验非双零 |
| uk_capability | instance_id | DEFAULT 0 NOT NULL |
| uk_metric_bucket | app_id, dimension_id | DEFAULT 0 NOT NULL |
| uk_policy_code | app_id | DEFAULT 0 NOT NULL |

这是本设计最容易在实现时被忽略的点：文档写「可空」，代码 insert null，唯一约束静默失效，防重全靠应用层——上线后并发一高就重复执行。

## 5. 索引总表与设计依据

| 表 | 索引 | 类型 | 支撑查询 |
|---|---|---|---|
| sch_schedule | idx_schedule_due(schedule_status, next_fire_at) | 普通 | 到期扫描 |
| sch_trigger_record | idx_trigger_job_time(job_id, scheduled_at) | 普通 | 任务触发历史 |
| exe_execution | idx_exe_status_time(execution_status, created_at) | 普通 | 运行中/失败列表 |
| exe_execution | idx_exe_job_time(job_id, created_at) | 普通 | 任务执行列表 |
| exe_execution | idx_exe_app_time(app_id, created_at) | 普通 | 应用隔离列表 |
| exe_execution_attempt | idx_attempt_lease(attempt_status, lease_expire_at) | 普通 | 租约过期扫描 |
| exe_execution | idx_execution_claim(execution_status, claim_deadline_at) | 普通 | 分发超时恢复扫描 |
| exe_executor_node | idx_group_status(executor_group_id, status) | 普通 | 路由选点 |
| exe_executor_node | idx_status_heartbeat(status, last_heartbeat_at) | 普通 | 失联扫描 |
| exe_executor_node_event | idx_node_occurred_at(executor_node_id, occurred_at) | 普通 | 节点事件时间线 |
| exe_executor_node_label | idx_label_lookup(label_key, label_value) | 普通 | 标签筛选 |
| msg_consume_record | idx_group_status_created(consumer_group_id, consume_status, created_at) | 普通 | 消费看板 |
| msg_publish_record | idx_topic_created(topic_id, created_at) | 普通 | 消息列表 |
| msg_publish_record | idx_publish_status(publish_status, created_at) | 普通 | 待发布/失败核对 |
| msg_consumer_offset | uk_group_topic_partition(consumer_group_id, topic_id, broker_partition) | 唯一 | 进度单行 |
| msg_subscription | idx_consumer_group(consumer_group_id, status) | 普通 | 订阅反查 |
| exe_retry_record | idx_exe_retry_plan(retry_status, next_retry_at) | 普通 | 到期重试扫描（核心） |
| exe_retry_record | idx_exe_retry_lease(lease_until) | 普通 | 租约恢复扫描 |
| msg_retry_record | idx_msg_retry_plan(retry_status, next_retry_at) | 普通 | 到期重试扫描（核心） |
| msg_retry_record | idx_msg_retry_lease(lease_until) | 普通 | 租约恢复扫描 |
| msg_dead_letter | idx_dl_status_time(dead_letter_status, created_at) | 普通 | 待处理死信（核心） |
| msg_dead_letter | idx_dl_group_time(consumer_group_id, created_at) | 普通 | 消费组死信查询 |
| msg_dead_letter | idx_dl_reason_time(dead_letter_reason, created_at) | 普通 | 死信原因统计 |
| cmp_compensation_record | idx_comp_status_next(compensation_status, next_retry_at) | 普通 | 补偿任务扫描（核心） |
| cmp_compensation_record | idx_comp_source(source_type, source_id) | 普通 | 来源业务查询 |
| cmp_compensation_attempt | idx_comp_att_time(compensation_id, created_at) | 普通 | 补偿历史查询 |
| cmp_compensation_event | idx_comp_event_time(compensation_id, created_at) | 普通 | 补偿事件查询 |
| retry_operation_record | idx_retry_op_query(retry_domain, retry_record_id, created_at) | 普通 | 重试操作查询 |
| dead_letter_operation_record | idx_dl_op_history(dead_letter_id, created_at) | 普通 | 死信操作历史 |
| sys_audit_log | idx_audit_time(created_at) | 普通 | 审计时间检索 |
| mon_alert_rule | idx_status_type(status, rule_type) | 普通 | 启用规则查询 |
| mon_alert_record | idx_status_severity(status, severity, first_fired_at) | 普通 | 告警列表（核心） |
| mon_alert_record | idx_target(target_type, target_id, first_fired_at) | 普通 | 按目标查询 |
| mon_alert_event | idx_alert_time(alert_id, occurred_at) | 普通 | 告警时间线 |
| mon_alert_silence | idx_status_time(status, start_at, end_at) | 普通 | 生效静默查询 |
| mon_notification_record | idx_status_retry(status, next_retry_at) | 普通 | 待投递扫描（核心） |
| mon_notification_record | idx_lease_until(lease_until) | 普通 | 超租约回收 |
| mon_metric_snapshot | idx_app_bucket_time(app_id, bucket_type, bucket_time) | 普通 | 工作台查询（核心） |
| sys_audit_security_event | idx_severity_handled(severity, handled, occurred_at) | 普通 | 待处理安全事件 |
| sys_login_record | idx_login_user_time(user_id, login_at) | 普通 | 登录记录检索 |
| sys_login_record | idx_login_result_time(login_result, login_at) | 普通 | 失败登录统计 |

### 5.1 设计依据说明

三条「扫描型」索引是本系统的性能命脉：

1. `idx_schedule_due`：调度器每秒都在查「到期且启用」。若走全表扫，任务量到十万级时扫描直接超时，调度精度无从谈起。
2. `idx_lease_expire`：租约过期检测。没有它，只能用 Redis 兜底，而 Redis 又不能作为正确性依据。
3. `idx_retry_plan`：重试扫描。缺失会让重试积压，最终演变成死信洪水。

**索引前导列的选择依据是 SQL 的实际过滤顺序**，不是「这个字段经常查」。例如 `(execution_status, created_at)` 而非 `(created_at, execution_status)`，因为状态等值在前、时间范围在后。

### 5.2 明确不建的索引

| 字段 | 不建理由 |
|---|---|
| msg_publish_record.message_key | 低选择性，写放大高；如需追踪用 (topic_id, message_key, created_at) |
| exe_execution.error_code | 极低选择性（多数为空） |
| *_status 单列（多数表） | 已被联合索引前导列覆盖 |
| 所有 TEXT / JSON 列 | MySQL 无法有效索引，改用生成列或弃用 |

## 6. 建表 SQL（核心表样例）

以下为关键表的 DDL 样例，用于验证设计可行性；完整 DDL 在实现阶段生成到 `03-数据库设计/ddl/`（尚未创建）。

### 6.1 sch_trigger_record

```sql
CREATE TABLE sch_trigger_record (
  id                  BIGINT        NOT NULL COMMENT '触发ID',
  app_id              BIGINT        NOT NULL COMMENT '应用ID',
  job_id              BIGINT        NOT NULL COMMENT '任务ID',
  schedule_id         BIGINT        NULL     COMMENT '调度计划ID，手动/API触发的防重由 trigger_dedupe_key 承担',
  trigger_code        VARCHAR(64)   NOT NULL COMMENT '触发唯一编码',
  trigger_type        VARCHAR(32)   NOT NULL COMMENT 'SCHEDULE/MANUAL/API/MESSAGE/RETRY/RECOVERY',
  trigger_source      VARCHAR(64)   NULL     COMMENT '触发来源',
  scheduled_at        DATETIME(3)   NULL     COMMENT '计划触发时间(UTC)',
  triggered_at        DATETIME(3)   NOT NULL COMMENT '实际触发时间(UTC)',
  schedule_version    INT           NULL     COMMENT '调度版本',
  job_version_no      INT           NOT NULL COMMENT '任务配置版本',
  trigger_status      VARCHAR(32)   NOT NULL COMMENT 'RECEIVED/CREATED/SKIPPED/REJECTED/FAILED',
  execution_id        BIGINT        NULL     COMMENT '关联执行实例ID',
  trigger_dedupe_key  VARCHAR(191)  NOT NULL COMMENT '统一防重键(非空，无自然键时用UUID)',
  idempotency_key     VARCHAR(128)  NULL     COMMENT '外部请求幂等键',
  skip_reason         VARCHAR(128)  NULL     COMMENT '跳过原因编码',
  failure_reason      VARCHAR(512)  NULL     COMMENT '失败原因',
  trigger_metadata    JSON          NULL     COMMENT '触发扩展信息',
  operator_id         BIGINT        NULL     COMMENT '操作人',
  created_at          DATETIME(3)   NOT NULL COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_trigger_dedupe (trigger_dedupe_key),
  UNIQUE KEY uk_trigger_code (trigger_code),
  KEY idx_trigger_job_time (job_id, triggered_at),
  KEY idx_trigger_schedule_time (job_id, schedule_id, scheduled_at),
  KEY idx_trigger_execution (execution_id),
  KEY idx_trigger_app_time (app_id, triggered_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
  COMMENT='调度触发记录';
```

关键点：`trigger_dedupe_key` **NOT NULL** 是防重的前提。若允许 NULL，MySQL 唯一索引对多行 NULL 不生效，防重会静默失效。
### 6.2 exe_execution

```sql
CREATE TABLE exe_execution (
  id                  BIGINT        NOT NULL COMMENT '执行ID',
  app_id              BIGINT        NOT NULL COMMENT '应用ID',
  job_id              BIGINT        NOT NULL COMMENT '任务ID',
  schedule_id         BIGINT        NULL     COMMENT '调度计划ID',
  trigger_id          BIGINT        NOT NULL COMMENT '触发记录ID',
  execution_no        VARCHAR(64)   NOT NULL COMMENT '执行编号(全局唯一)',
  idempotency_key     VARCHAR(128)  NULL     COMMENT '业务幂等键',
  execution_status    VARCHAR(32)   NOT NULL COMMENT '执行状态',
  execution_type      VARCHAR(32)   NOT NULL COMMENT 'SCHEDULE/MANUAL/API/MESSAGE/REPLAY/RECOVERY',
  priority            INT           NOT NULL DEFAULT 0 COMMENT '执行优先级',
  scheduled_at        DATETIME(3)   NULL     COMMENT '原计划执行时间',
  queued_at           DATETIME(3)   NULL     COMMENT '进入待执行队列时间',
  claim_deadline_at   DATETIME(3)   NULL     COMMENT '领取超时判定时间(分发后起算)',
  started_at          DATETIME(3)   NULL     COMMENT '首次开始时间',
  finished_at         DATETIME(3)   NULL     COMMENT '最终结束时间',
  timeout_seconds     INT           NOT NULL COMMENT '执行超时秒',
  max_attempts        INT           NOT NULL DEFAULT 1 COMMENT '最大尝试次数',
  attempt_count       INT           NOT NULL DEFAULT 0 COMMENT '已创建尝试次数',
  current_attempt_id  BIGINT        NULL     COMMENT '当前有效AttemptID',
  current_attempt_no  INT           NOT NULL DEFAULT 0 COMMENT '当前Attempt编号',
  job_version_no      INT           NOT NULL COMMENT '任务版本',
  input_snapshot      JSON          NULL     COMMENT '执行输入快照',
  output_summary      JSON          NULL     COMMENT '执行结果摘要',
  error_code          VARCHAR(64)   NULL     COMMENT '最终错误编码',
  error_message       VARCHAR(1024) NULL     COMMENT '最终错误信息',
  cancel_requested_at DATETIME(3)   NULL     COMMENT '取消请求时间',
  status_version      BIGINT        NOT NULL DEFAULT 0 COMMENT '状态版本(每次变更+1)',
  created_at          DATETIME(3)   NOT NULL COMMENT '创建时间',
  updated_at          DATETIME(3)   NOT NULL COMMENT '更新时间',
  created_by          BIGINT        NULL     COMMENT '创建人',
  PRIMARY KEY (id),
  UNIQUE KEY uk_execution_no (execution_no),
  KEY idx_execution_job_status (job_id, execution_status, created_at),
  KEY idx_execution_app_status (app_id, execution_status, created_at),
  KEY idx_execution_queue (execution_status, priority, queued_at),
  KEY idx_execution_claim (execution_status, claim_deadline_at),
  KEY idx_execution_created (created_at),
  KEY idx_execution_schedule (schedule_id, scheduled_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
  COMMENT='执行实例';
```

说明：`uk_execution_idempotency` 未直接建在 `idempotency_key` 上，因为该列可空。若需数据库层幂等约束，按 DB-04 §14 方案 B 增加生成列：

```sql
ALTER TABLE exe_execution
  ADD COLUMN idem_uniq VARCHAR(191)
    GENERATED ALWAYS AS (IF(idempotency_key IS NULL OR idempotency_key = '', CONCAT('__no_idem__:', execution_no), idempotency_key)) STORED,
  ADD UNIQUE KEY uk_execution_idempotency (app_id, idem_uniq);
```

**该生成列依赖的 MySQL 版本下限需实建验证**（见 ARCH-09 DEC-09 未冻结项）。

注意：本方案使用 **STORED 生成列 + 普通唯一索引**，不涉及函数索引。8.0.13 是函数索引的引入版本，与本方案不同源；生成列自 MySQL 5.7 起即支持。因此**不得直接引用 8.0.13 作为结论**，应以目标版本的实际建表验证为准（`SHOW CREATE TABLE` + 唯一约束生效验证）。

若目标版本验证失败，改用应用层哨兵值写入（需补哨兵冲突防护与业务校验）。
### 6.3 msg_consume_record

```sql
CREATE TABLE msg_consume_record (
  id                    BIGINT        NOT NULL COMMENT '主键',
  consume_record_id     VARCHAR(64)   NOT NULL COMMENT '消费记录唯一ID',
  message_id            VARCHAR(64)   NOT NULL COMMENT '平台消息ID',
  consumer_group_id     BIGINT        NOT NULL COMMENT '消费组ID',
  topic_id              BIGINT        NOT NULL COMMENT '逻辑主题ID',
  consumer_instance_id  VARCHAR(100)  NULL     COMMENT '消费者实例ID',
  executor_node_id      BIGINT        NULL     COMMENT '执行器节点ID',
  broker_partition      VARCHAR(100)  NULL     COMMENT 'Broker分片',
  broker_offset         VARCHAR(100)  NULL     COMMENT 'Broker Offset',
  idempotency_key       VARCHAR(128)  NOT NULL COMMENT '消费幂等键',
  consume_status        TINYINT       NOT NULL DEFAULT 0 COMMENT '0待处理/1处理中/2成功/3失败/4待重试/5超时/6未知',
  consume_attempt       INT           NOT NULL DEFAULT 1 COMMENT '当前消费尝试次数',
  started_at            DATETIME(3)   NULL     COMMENT '开始处理时间',
  completed_at          DATETIME(3)   NULL     COMMENT '完成时间',
  duration_ms           BIGINT        NULL     COMMENT '消费耗时',
  ack_status            TINYINT       NOT NULL DEFAULT 0 COMMENT '0未确认/1已确认/2确认失败/3未知/4拒绝',
  acknowledged_at       DATETIME(3)   NULL     COMMENT 'ACK时间',
  error_code            VARCHAR(100)  NULL     COMMENT '错误码',
  error_message         VARCHAR(1000) NULL     COMMENT '错误信息',
  result_digest         VARCHAR(128)  NULL     COMMENT '处理结果摘要',
  trace_id              VARCHAR(100)  NULL     COMMENT '链路追踪ID',
  created_at            DATETIME(3)   NOT NULL COMMENT '创建时间',
  updated_at            DATETIME(3)   NOT NULL COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_group_message (consumer_group_id, message_id),
  UNIQUE KEY uk_consume_record_id (consume_record_id),
  KEY idx_group_status_created (consumer_group_id, consume_status, created_at),
  KEY idx_topic_created (topic_id, created_at),
  KEY idx_instance_status (consumer_instance_id, consume_status),
  KEY idx_trace_id (trace_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
  COMMENT='消息消费记录';
```

`uk_group_message` 是消费幂等的**核心防线**：重复投递时插入冲突即识别为重复，比「先查再插」可靠且天然抗并发。

`consume_status` 与 `ack_status` 必须独立：消费成功但 ACK 失败是真实存在的窗口，合为一个字段就无法区分「业务失败」与「确认失败」。
### 6.4 msg_dead_letter

```sql
CREATE TABLE msg_dead_letter (
  id                  BIGINT        NOT NULL COMMENT '死信ID',
  source_type         VARCHAR(32)   NOT NULL COMMENT 'JOB/MESSAGE',
  app_id              BIGINT        NOT NULL COMMENT '应用ID',
  source_id           BIGINT        NOT NULL COMMENT '来源ID(job_id或topic_id)',
  execution_id        BIGINT        NOT NULL DEFAULT 0 COMMENT '执行ID，消息死信为0',
  consume_record_id   BIGINT        NOT NULL DEFAULT 0 COMMENT '消费记录ID，任务死信为0',
  message_id          VARCHAR(64)   NULL     COMMENT '原始消息ID',
  reason              VARCHAR(32)   NOT NULL COMMENT '进入死信原因',
  error_type          VARCHAR(32)   NULL     COMMENT '错误分类',
  error_code          VARCHAR(64)   NULL     COMMENT '错误码',
  error_message       VARCHAR(2048) NULL     COMMENT '错误摘要',
  error_detail_ref    VARCHAR(512)  NULL     COMMENT '堆栈引用',
  retry_count         INT           NOT NULL DEFAULT 0 COMMENT '已重试次数',
  first_failed_at     DATETIME(3)   NOT NULL COMMENT '首次失败',
  last_failed_at      DATETIME(3)   NOT NULL COMMENT '最近失败',
  dl_status           VARCHAR(32)   NOT NULL COMMENT '死信状态',
  handled_by          BIGINT        NULL     COMMENT '最近处理人',
  handled_at          DATETIME(3)   NULL     COMMENT '最近处理时间',
  trace_id            VARCHAR(64)   NULL     COMMENT '追踪ID',
  version             INT           NOT NULL DEFAULT 0 COMMENT '乐观锁版本',
  created_at          DATETIME(3)   NOT NULL COMMENT '创建时间',
  updated_at          DATETIME(3)   NOT NULL COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_dl_source (source_type, execution_id, consume_record_id),
  KEY idx_dl_status_time (dl_status, created_at),
  KEY idx_dl_app_time (app_id, created_at),
  KEY idx_dl_source_id (source_type, source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
  COMMENT='死信记录';
```

## 7. 数据字典（状态枚举）

### 7.1 任务与调度

| 枚举 | 取值 |
|---|---|
| job_type | HANDLER / HTTP / MESSAGE / SCRIPT |
| execution_mode | SYNC / ASYNC / STREAM |
| job_status | DRAFT / ENABLED / PAUSED / DISABLED / ARCHIVED |
| concurrency_policy | ALLOW / SERIAL / DISCARD / REPLACE |
| schedule_type | CRON / FIXED_RATE / FIXED_DELAY / ONCE / CALENDAR |
| misfire_policy | SKIP / FIRE_ONCE / FIRE_ALL / NEXT_ONLY |
| overlap_policy | ALLOW / SKIP / QUEUE / REPLACE |
| schedule_status | ENABLED / PAUSED / DISABLED |
| trigger_type | SCHEDULE / MANUAL / MISFIRE / DEPENDENT / RETRY |
| trigger_status | RECEIVED / EXECUTION_CREATED / SKIPPED / FAILED |

### 7.2 执行与执行器

| 枚举 | 取值 |
|---|---|
| execution_status | PENDING / QUEUED / DISPATCHED / RUNNING / SUCCESS / FAILED / TIMEOUT / RETRY_WAITING / CANCELLED / DEAD |
| 执行终态 | SUCCESS / FAILED / TIMEOUT / CANCELLED / DEAD |
| attempt_status | CREATED / DISPATCHED / RUNNING / SUCCESS / FAILED / TIMEOUT / CANCELLED / LOST |
| event_type | RECEIVED / STARTED / PROGRESS / SUCCEEDED / FAILED / TIMEOUT / CANCELLED / CANCEL_RESULT |
| lease_status | ACTIVE / EXPIRED / RELEASED / REVOKED |
| dispatch_status | SENT / ACKED / TIMEOUT / ABANDONED |
| dispatch_channel | HTTP / MQ |
| instance_status | STARTING / ONLINE / SUSPECT / OFFLINE / DRAINING / DISABLED |
| routing_strategy | RANDOM / ROUND_ROBIN / LEAST_RUNNING / CONSISTENT_HASH / FIRST_AVAILABLE |
| capability_type | HANDLER / TAG / RESOURCE |

### 7.3 消息

| 枚举 | 取值 |
|---|---|
| broker_type | KAFKA / RABBITMQ / ROCKETMQ |
| consume_mode | CONCURRENT / ORDERED |
| ack_mode | AUTO / MANUAL |
| produce_status | ACCEPTED / SENT / FAILED |
| consume_status | RECEIVED / PROCESSING / SUCCESS / FAILED / RETRY_WAITING / DEAD |
| attempt_status（消费） | CREATED / PROCESSING / SUCCESS / FAILED / TIMEOUT / ACK_FAILED |
| ack_result | ACKED / NACKED / COMMIT_FAILED / SKIPPED |
| outbox_status | PENDING / PUBLISHED / FAILED |

### 7.4 恢复

| 枚举 | 取值 |
|---|---|
| scope_type | JOB / MESSAGE |
| backoff_type | FIXED / LINEAR / EXPONENTIAL / EXPONENTIAL_JITTER |
| error_type | TRANSIENT / RATE_LIMIT / TIMEOUT / BUSINESS / VALIDATION / AUTH / RESOURCE / UNKNOWN |
| retry_status | SCHEDULED / DISPATCHED / SUCCEEDED / FAILED / EXHAUSTED |
| 死信 reason | MAX_RETRY_EXCEEDED / WINDOW_EXCEEDED / NON_RETRYABLE / MANUAL / PROTECTION_THRESHOLD |
| dl_status | PENDING / RETRYING / RESOLVED / TERMINATED / EXPIRED |
| operation_type | RETRY / REPLAY / TERMINATE / RESOLVE / COMPENSATE |
| operation_status | SUBMITTED / EXECUTING / SUCCEEDED / FAILED / CANCELLED |
| check_status | CHECKED_CONSISTENT / CHECKED_INCONSISTENT / CHECK_FAILED |
| action_taken | NONE / REPLAY / MANUAL_FIX / ESCALATED |

### 7.5 监控与安全

| 枚举 | 取值 |
|---|---|
| severity | INFO / WARNING / ERROR / CRITICAL |
| alert_status | FIRING / ACKNOWLEDGED / RESOLVED / SILENCED / CLOSED |
| condition_op | GT / LT / EQ / CONSECUTIVE_FAIL / SUSTAINED |
| resource_scope | PLATFORM / APP / JOB / TOPIC / GROUP / EXECUTOR |
| bucket_type | HOUR / DAY |
| sample_status | COMPLETE / PARTIAL / ESTIMATED |
| channel_type | WEBHOOK / EMAIL / IM / SMS |
| send_status | PENDING / SENT / FAILED |
| operator_type | USER / SYSTEM / APP |
| data_scope | ALL / APP / SELF / CUSTOM |
| credential_type | PRODUCER / CONSUMER / EXECUTOR / ADMIN |
| credential_status | ACTIVE / REVOKED / EXPIRED |
| user_status | ENABLED / DISABLED / LOCKED / PENDING |
| config_type | STRING / NUMBER / BOOLEAN / JSON / SECRET |
| config_group | SCHEDULER / EXECUTOR / RETRY / MESSAGING / LOGGING / ALERT / SECURITY / SYSTEM |
| effective_mode | RUNTIME / RESTART |
| retention data_type | EXECUTION / EXECUTION_ATTEMPT / EXECUTION_EVENT / EXECUTION_LOG / TRIGGER / MESSAGE_PRODUCTION / MESSAGE_CONSUME / MESSAGE_ATTEMPT / DEAD_LETTER / RETRY_RECORD / AUDIT_LOG / SECURITY_EVENT / ALERT_HISTORY / METRIC_SNAPSHOT_HOUR / METRIC_SNAPSHOT_DAY |

## 8. 初始化数据

### 8.1 必要初始化

| 数据 | 说明 |
|---|---|
| 超级管理员用户 | 首次部署创建，强制首次登录改密 |
| 内置角色 6 条 | SUPER_ADMIN / PLATFORM_ADMIN / APP_ADMIN / DEVELOPER / OPERATOR / AUDITOR |
| 权限资源 | 按 [PRD-02](../01-产品需求文档/02-用户角色与权限需求.md) §7.2 编码清单**全量**初始化（唯一基线）；不得遗漏 `retry:*` / `compensation:*`，不得出现 `dead-letter:*` 形式 |
| 角色权限映射 | 内置角色的初始授权 |
| 默认重试策略 | app_id=0，指数退避，3 次，30 分钟窗口 |
| 默认告警规则 | 按 PRD-07 第 11 节六类初始规则 |

### 8.2 禁止初始化

- 示例业务任务、示例消息、示例执行记录——这些会污染统计口径，让工作台数据从第一天起就不可信。
- 测试用的固定凭证。

## 9. 验收标准

| 编号 | 验收项 | 标准 |
|---|---|---|
| DB09-AC-01 | 表名映射 | 逻辑表名与物理表名一一对应且有据可查 |
| DB09-AC-02 | ER 完整 | 所有核心表在 ER 图中出现 |
| DB09-AC-03 | 唯一约束 | 防重约束清单完整 |
| DB09-AC-04 | NULL 处理 | 所有涉及可空列的唯一约束已改为哨兵值 |
| DB09-AC-05 | 扫描索引 | 三条扫描型索引存在并 EXPLAIN 验证 |
| DB09-AC-06 | DDL 可执行 | 样例 DDL 在 MySQL 8 上可直接执行 |
| DB09-AC-07 | 数据字典 | 所有状态枚举有唯一定义来源 |
| DB09-AC-08 | 平台表覆盖 | sys_config / sys_dictionary / sys_retention_policy 均有完整结构 |
| DB09-AC-09 | 交付边界 | DDL 未交付状态在文档中显式声明，不被误认为已完成初始化 |

## 10. DDL 交付范围与阶段约定

### 10.1 本批次交付边界（明确）

| 交付物 | 本批次状态 |
|---|---|
| 数据库规范 | 已完成（DB-01） |
| 逻辑表结构、字段、索引、约束设计 | 已完成（DB-02～DB-08） |
| 逻辑模型与物理模型映射 | 已完成（本文第 2 节） |
| 全局 ER | 已完成（本文第 3 节） |
| 唯一约束与索引总表 | 已完成（本文第 4、5 节） |
| 数据字典（枚举） | 已完成（本文第 7 节） |
| 核心表 DDL 样例（4 张，验证可行性） | 已完成（本文第 6 节） |
| **完整可执行 DDL（全部表）** | **未交付**，见 10.2 |
| **Flyway / Liquibase 迁移脚本** | **未交付**，见 10.2 |
| **初始化数据脚本** | **未交付**，见 10.2 |
| **回滚脚本** | **未交付**，见 10.2 |

**本批次不构成数据库初始化交付物。** 不能据此声称「数据库已完成」，只能称为「数据库逻辑设计完成」。

### 10.2 DDL 分阶段交付策略

| 阶段 | DDL 交付内容 | 要求 |
|---|---|---|
| 数据库设计阶段（当前） | 表结构、字段、索引、约束设计 | 逻辑设计完成 |
| 技术选型冻结阶段 | 完整字段类型、默认值、约束、字符集 | 物理设计完成 |
| 开发初始化阶段 | 完整建表 SQL，可直接执行 | 可在空库一次建成 |
| 集成测试阶段 | 初始化数据、升级脚本 | 可重复部署 |
| 生产发布阶段 | 正式迁移脚本、回滚方案 | 可审计、可恢复 |

**前置条件**：技术选型冻结（见 [DJMP-ARCH-09](../02-系统架构设计/09-技术决策与架构风险清单.md) 第 5 节与第 5.1 节清单）完成前不生成最终 DDL。当前未冻结项会影响字段类型与默认值：

| 未冻结项 | 影响 |
|---|---|
| 分布式 ID 方案 | 主键类型（BIGINT 雪花 / 号段 / UUID 变体）、是否分库 |
| 数据库迁移工具 | 脚本命名与目录（Flyway vs Liquibase） |
| ORM 方案 | 是否需要为 MyBatis-Plus 增加逻辑删除列 |
| MySQL 具体版本 | 是否可用 8.0.13+ 函数索引、8.0.19+ JSON 索引 |
| 消息中间件选型 | `msg_*` 表的分区/位点字段是否需要调整 |

### 10.3 建议目录结构（实现阶段创建）

```
database/
├── ddl/
│   ├── V001__create_identity_tables.sql
│   ├── V002__create_application_tables.sql
│   ├── V003__create_job_tables.sql
│   ├── V004__create_scheduler_tables.sql
│   ├── V005__create_execution_tables.sql
│   ├── V006__create_executor_tables.sql
│   ├── V007__create_messaging_tables.sql
│   ├── V008__create_retry_and_dead_letter_tables.sql
│   ├── V009__create_observability_tables.sql
│   └── V010__create_system_management_tables.sql
├── migration/
├── seed/
├── rollback/
└── README.md
```

按数据域拆分版本，与本文第 2 节的模块前缀一一对应。`V010` 承载 `sys_config` / `sys_dictionary` / `sys_retention_policy`。

### 10.4 其余待办

| 事项 | 状态 | 计划 |
|---|---|---|
| 完整 DDL 文件 | 未交付 | 选型冻结后生成到 `database/ddl/` |
| 分区方案细化 | 仅方向 | 容量评估后确定分区键 |
| Flyway 迁移脚本 | 未交付 | 与 DDL 同期产出 |
| 初始化数据脚本 | 未交付 | 开发初始化阶段 |
| 回滚脚本 | 未交付 | 生产发布阶段 |
## 11. 关联文档

- [DJMP-DB-01：数据库总体设计与规范](./01-数据库总体设计与规范.md)
- [DJMP-DB-02：用户、权限与应用管理表](./02-用户权限与应用管理表.md)
- [DJMP-DB-03：任务定义与调度计划表](./03-任务定义与调度计划表.md)
- [DJMP-DB-04：触发记录与执行实例表](./04-触发记录与执行实例表.md)
- [DJMP-DB-05：执行器与节点管理表](./05-执行器与节点管理表.md)
- [DJMP-DB-06：消息、消费组与消费记录表](./06-消息消费组与消费记录表.md)
- [DJMP-DB-07：重试、死信与补偿表](./07-重试死信与补偿表.md)
- [DJMP-DB-08：监控、告警与审计表](./08-监控告警与审计表.md)
- [DJMP-ARCH-06：数据架构与数据流设计](../02-系统架构设计/06-数据架构与数据流设计.md)

## 12. 变更记录

| 版本 | 日期 | 变更内容 |
|---|---|---|
| V1.0 | 2026-12-10 | 建立表名映射、全局 ER、唯一约束与索引总表、样例 DDL 与数据字典 |
| V1.1 | 2026-12-10 | Batch 04 纠偏：三张平台级表已补齐（不再是缺口）；同步 DB-04 六表结构（移除 lease/dispatch 独立表，改内嵌）；`uk_sch_trigger_dedup` → `uk_trigger_dedupe`；新增第 10.2 节 DDL 分阶段交付策略与前置条件 |
| V1.2 | 2026-12-10 | 同步 DB-05 四表结构：`executor_group`→`exe_executor_group`、`executor_instance`→`exe_executor_node`、`executor_capability`→`exe_executor_node_label`、`executor_heartbeat_history`→`exe_executor_node_event`；ER 图与约束索引同步 |
| V1.3 | 2026-12-10 | 同步 DB-06 六表结构：`msg_production_record`→`msg_publish_record`；移除 `msg_consume_attempt`（交 DB-07）与 `msg_outbox`（迁 DB-04）；`msg_offset_snapshot`→`msg_consumer_offset`（单行 UPSERT）；新增 `msg_subscription`；`uk_consume`→`uk_group_message`；重写消费记录 DDL 样例 |
| V1.4 | 2026-12-10 | 同步 DB-07 九表：`recovery_*` 五表作废，改为 `retry_policy` / `exe_retry_record` / `msg_retry_record` / `msg_dead_letter` / `cmp_compensation_record`+`_attempt`+`_event` / `retry_operation_record` / `dead_letter_operation_record`；ER、唯一约束、索引、DDL 样例同步 |
| V1.5 | 2026-12-10 | 同步 DB-08 九表：`monitor_*`→`mon_*`、`audit_*`→`sys_audit_*`；新增 `mon_alert_silence`（静默独立生命周期）与 `mon_notification_channel`（渠道与投递分离）；保留 `mon_metric_snapshot`、`sys_audit_security_event`（需求与保留策略依赖）；补 ER、唯一约束、索引 |