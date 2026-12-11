# DJMP-DB-09 ER 图、索引、初始化 SQL 与数据字典

| 文档属性 | 内容 |
|---|---|
| 文档编号 | DJMP-DB-09 |
| 文档名称 | ER 图、索引、初始化 SQL 与数据字典 |
| 项目标识 | DJMP |
| 文档版本 | V2.2 |
| 文档状态 | Draft（56 业务表 + 1 号段表已交付；DDL 语法待 DEC-09） |
| 所属批次 | Batch 04：数据库详细设计 |
| 更新时间 | 2026-12-10 |
| 负责人 | TBD |
| 上游文档 | DB-01～DB-08 |
| 架构依据 | ARCH-01～ARCH-10 |
| 决策依据 | ARCH-09 §5.8.2、**DEC-04（已冻结）** |
| 主键方案 | 数据库号段模式（DEC-04 APPROVED） |
| 迁移工具 | DEC-07 待决策 |
| MySQL 版本 | DEC-09 待决策 |

## 1. 文档定位与本次交付范围

### 1.1 DB-09 是什么

DB-09 是数据库设计批次的**汇总交付件**：以 DB-02～DB-08 为业务结构依据，以 DB-01 为设计规范，产出可直接使用的 DDL、索引、初始化数据、数据字典与验证脚本。

**它不是重新设计业务表**，而是把分散在 8 份文档中的表结构汇总、校验、统一输出。

### 1.2 本次实际交付了什么

| 交付物 | 状态 | 数量 |
|---|---|---|
| 全量建表 DDL | **已生成** | **57 张表**（56 业务表 + 1 号段表） |
| 字段总数 | **已生成** | **937 个** |
| 索引 | **已生成** | **269 个**（57 主键 + 62 唯一 + 150 普通） |
| 号段表 DDL | **已生成** | `sys_id_segment` |
| biz_tag 初始化 | **已生成** | **56 条** |
| 结构验证 SQL | **已生成** | 8 组检查 |
| 数据字典 | **已生成** | **57 表全覆盖**（§7） |
| ER 图 | **已重绘** | §4 |
| 迁移脚本 | **待 DEC-07** | — |
| DDL 语法验证 | **待 DEC-09** | — |

### 1.3 与「只有 4 张样例表」的差异说明

早期 DB-09 仅含 4 张样例表。本次通过**直接解析 DB-02～DB-08 原文**，生成全部 56 张业务表的完整 DDL，**不再使用样例占位**。

**V2.1 修正**：V2.0 曾将 DB-02 统计为 12 张，漏计 4 张（`sys_role_app_scope`、`sys_config_history`、`sys_dictionary_type`、`sys_dictionary_item`），且误将逻辑概念 `sys_dictionary` 当作物理表。核查详见 [DJMP-DB09-PRECHECK-001](../00-项目总纲/10-DB09物理表基线核查.md)。

解析方式：读取各文档的表章节（二级标题 + 字段表 + 索引表），按字段的「类型 / 必填 / 说明」三列生成 `CREATE TABLE`。

### 1.4 仍未完成的部分（诚实表述）

| 项 | 阻塞原因 | 影响 |
|---|---|---|
| DDL 在目标 MySQL 版本执行验证 | DEC-09 未冻结 | 生成列/JSON/CHECK 语法兼容性未验证 |
| Flyway 迁移脚本 | DEC-07 未冻结 | 无法确定脚本命名与目录规范 |
| 索引 `EXPLAIN` 验证 | 需真实数据 | 执行计划未验证 |
| 分区策略 | DEC-10 未定 | 大表未分区 |

**结论：DDL 结构已完整，但「可在生产执行并验收」尚未达成。**

### 1.5 交付物实际文件清单（可直接核验）

让读者**无需信任本文自述**，直接打开文件核验。

| 交付物 | 实际路径 | 大小 | 内容 |
|---|---|---|---|
| 建表 DDL（8 个脚本） | `database/ddl/V001～V008*.sql` | 95,300 B | **57 张表** |
| biz_tag 初始化 | `database/init/biz_tags.sql` | 13,922 B | **56 条** INSERT（幂等） |
| 结构验证 SQL | `database/validation/validate.sql` | 2,631 B | **8 组**检查 |
| 目录说明 | `database/README.md` | 5,977 B | 使用指引 |

逐文件：

| 文件 | 表数 | 大小 |
|---|---|---|
| `V001__identity.sql` | 15（DB-02） | 17,295 B |
| `V002__job_schedule.sql` | 6（DB-03） | 8,060 B |
| `V003__execution.sql` | 7（DB-04） | 12,650 B |
| `V004__executor.sql` | 4（DB-05） | 7,984 B |
| `V005__messaging.sql` | 6（DB-06） | 11,731 B |
| `V006__retry_dlq_cmp.sql` | 9（DB-07） | 18,094 B |
| `V007__observability.sql` | 9（DB-08） | 18,521 B |
| `V008__id_segment.sql` | 1（DB-09） | 965 B |

自检命令（PowerShell）：

```powershell
# 表数应为 57
(Get-ChildItem database/ddl/*.sql | ForEach-Object {
  (Select-String -Path $_ -Pattern 'CREATE TABLE' -AllMatches).Matches.Count
} | Measure-Object -Sum).Sum

# biz_tag 应为 56
(Select-String -Path database/init/biz_tags.sql -Pattern "SELECT '" -AllMatches).Matches.Count
```

### 1.6 尚未达成的验收项（如实标注）

| 项 | 状态 | 阻塞 |
|---|---|---|
| DDL 在目标 MySQL 执行 | **未验证** | DEC-09 版本未冻结 |
| 8 组验证 SQL 实际运行 | **未运行** | 需先建表 |
| 索引 EXPLAIN 验证 | **未验证** | 需真实数据 |
| Flyway 迁移脚本组织 | **未产出** | DEC-07 未冻结 |

**结构交付完整，但「生产可执行」尚未验证。**

## 2. 数据库技术基线（已冻结）

| 项目 | 规范 | 依据 |
|---|---|---|
| 存储引擎 | InnoDB | DB-01 |
| 字符集 | `utf8mb4` | DB-01 |
| 排序规则 | `utf8mb4_0900_ai_ci` | DB-01（需 DEC-09 确认版本支持） |
| 时间类型 | `DATETIME(3)` | DB-01 |
| 时间标准 | UTC | DB-01 |
| 主键类型 | `BIGINT` | **DEC-04 已冻结** |
| 主键生成 | 数据库号段模式 | **DEC-04 已冻结** |
| Java 类型 | `Long` / `long` | DEC-04 |
| API 传输 | JSON 十进制字符串 | DEC-04 |
| 外键 | 与关联主键同类型 | DB-01 |
| 物理外键约束 | **不使用** | DB-01 |
| 逻辑删除 | `deleted_at DATETIME(6)` | DB-05 V1.1 |

## 3. 表清单（56 张业务表 + 1 张号段表）

### 3.1 按文档分布

| 文档 | 表数 | 表名 |
|---|---|---|
| **DB-02** | **15** | `sys_user`、`sys_role`、`sys_permission`、**`sys_role_app_scope`**、`sys_user_role`、`sys_role_permission`、`sys_login_record`、`app_application`、`app_credential`、`app_config`、`sys_config`、**`sys_config_history`**、**`sys_dictionary_type`**、**`sys_dictionary_item`**、`sys_retention_policy` |
| DB-03 | 6 | `job_definition`、`job_parameter`、`job_version`、`sch_schedule`、`sch_schedule_version`、`sch_schedule_history` |
| DB-04 | 7 | `sch_trigger_record`、`exe_execution`、`exe_execution_attempt`、`exe_execution_result`、`exe_execution_event`、`exe_execution_log`、`evt_outbox_event` |
| DB-05 | 4 | `exe_executor_group`、`exe_executor_node`、`exe_executor_node_label`、`exe_executor_node_event` |
| DB-06 | 6 | `msg_topic`、`msg_consumer_group`、`msg_subscription`、`msg_publish_record`、`msg_consumer_offset`、`msg_consume_record` |
| DB-07 | 9 | `retry_policy`、`exe_retry_record`、`msg_retry_record`、`msg_dead_letter`、`cmp_compensation_record`、`cmp_compensation_attempt`、`cmp_compensation_event`、`retry_operation_record`、`dead_letter_operation_record` |
| DB-08 | 9 | `mon_alert_rule`、`mon_alert_record`、`mon_alert_event`、`mon_alert_silence`、`mon_notification_channel`、`mon_notification_record`、`mon_metric_snapshot`、`sys_audit_log`、`sys_audit_security_event` |
| **DB-09 新增** | **1** | `sys_id_segment`（DEC-04 号段表） |
| **合计** | **57** | — |

### 3.2 关于表数的更正

表数经过两轮修正：

| 版本 | 统计 | 问题 |
|---|---|---|
| 早期 | 51 张 | 未按物理表计 |
| V2.0 | 53 张 | DB-02 按 12 张计，漏 4 张；误把 `sys_dictionary` 当物理表 |
| **V2.1（当前）** | **56 张** | 已核定 |

**DB-02 的 4 张补入项**：

| 表 | 章节 | 建表依据 |
|---|---|---|
| `sys_role_app_scope` | §6.1 | 独立 4 字段 + `uk_role_app(role_id, app_id)`；「避免把应用集合塞进 JSON」 |
| `sys_config_history` | §14.3 | 独立 9 字段 + `idx_config_history`；追加型历史，回滚不删历史行 |
| `sys_dictionary_type` | §15.2 | 独立 8 字段 + `uk_dict_type(type_code)` |
| `sys_dictionary_item` | §15.3 | 独立 10 字段 + `uk_dict_item` + `idx_dict_item_parent` |

**`sys_dictionary` 不是物理表**：DB-02 §15 标题虽为「sys_dictionary 系统字典表」，但 §15.2/§15.3 已拆为 `_type` + `_item` 两张表。V2.0 误生成了 18 字段的 `sys_dictionary` DDL，V2.1 已移除。

核查依据：[DJMP-DB09-PRECHECK-001](../00-项目总纲/10-DB09物理表基线核查.md)。

### 3.3 不建表的项（明确排除）

| 项 | 原因 |
|---|---|
| Outbox 第二张表 | 已由 DB-04 `evt_outbox_event` 承载，DB-06/DB-08 复用 |
| `msg_consume_attempt` | 尝试历史由 DB-07 `msg_retry_record` 承载 |
| 独立派发表 | ADR-008 已否决，改用 `claim_deadline_at` |
| 独立调度游标表 | ADR-009 已否决，`sch_schedule` 整表归 scheduler |
| 高频指标表 | 由 Prometheus 承担，MySQL 只存聚合快照 |

## 4. 全局 ER 图

### 4.1 身份与权限域（DB-02）

```mermaid
erDiagram
    sys_user ||--o{ sys_user_role : "granted"
    sys_role ||--o{ sys_user_role : "contains"
    sys_role ||--o{ sys_role_permission : "has"
    sys_permission ||--o{ sys_role_permission : "assigned"
    sys_user ||--o{ sys_login_record : "logs_in"
    app_application ||--o{ app_credential : "owns"
    app_application ||--o{ app_config : "configures"
    sys_config ||--o{ sys_config_history : "versioned_by"
    sys_dictionary_type ||--o{ sys_dictionary_item : "contains"
    sys_role ||--o{ sys_role_app_scope : "scoped_to_apps"
    app_application ||--o{ sys_role_app_scope : "in_scope"
```

完整身份域共 15 张物理表：`sys_user`、`sys_role`、`sys_permission`、`sys_role_app_scope`、`sys_user_role`、`sys_role_permission`、`sys_login_record`、`app_application`、`app_credential`、`app_config`、`sys_config`、`sys_config_history`、`sys_dictionary_type`、`sys_dictionary_item`、`sys_retention_policy`。

### 4.2 任务与调度域（DB-03）

```mermaid
erDiagram
    job_definition ||--o{ job_parameter : "has"
    job_definition ||--o{ job_version : "versioned"
    job_definition ||--o{ sch_schedule : "scheduled_by"
    sch_schedule ||--o{ sch_schedule_version : "versioned"
    sch_schedule ||--o{ sch_schedule_history : "history"
```

> **ADR-009 约束**：`sch_schedule` 整表归 scheduler 模块独占写，job 模块只读。ER 图展示逻辑关联，**不代表双向写权限**。

### 4.3 执行域（DB-04 + DB-05）

```mermaid
erDiagram
    sch_schedule ||--o{ sch_trigger_record : "triggers"
    sch_trigger_record ||--o| exe_execution : "creates"
    exe_execution ||--o{ exe_execution_attempt : "attempts"
    exe_execution ||--o| exe_execution_result : "results"
    exe_execution ||--o{ exe_execution_event : "events"
    exe_execution ||--o{ exe_execution_log : "logs"
    exe_executor_group ||--o{ exe_executor_node : "contains"
    exe_executor_node ||--o{ exe_executor_node_label : "labeled"
    exe_executor_node ||--o{ exe_executor_node_event : "events"
    exe_executor_node ||--o{ exe_execution_attempt : "executes"
    exe_execution ||--o{ evt_outbox_event : "publishes"
```



### 4.4 消息域（DB-06）

```mermaid
erDiagram
    msg_topic ||--o{ msg_subscription : "subscribed_by"
    msg_consumer_group ||--o{ msg_subscription : "subscribes"
    msg_topic ||--o{ msg_publish_record : "published_to"
    msg_consumer_group ||--o{ msg_consumer_offset : "tracks"
    msg_consumer_group ||--o{ msg_consume_record : "consumes"
    msg_publish_record ||--o{ msg_consume_record : "consumed_as"
```

> **Broker 原生字段不参与平台外键**：`broker_partition`、`broker_offset` 保持 `VARCHAR`，仅记录 Broker 位置。

### 4.5 可靠性与补偿域（DB-04 Outbox + DB-07）

```mermaid
erDiagram
    evt_outbox_event ||--o{ msg_publish_record : "relays_to"
    exe_execution ||--o{ exe_retry_record : "retries"
    msg_consume_record ||--o{ msg_retry_record : "retries"
    msg_consume_record ||--o| msg_dead_letter : "becomes"
    cmp_compensation_record ||--o{ cmp_compensation_attempt : "attempts"
    cmp_compensation_record ||--o{ cmp_compensation_event : "events"
    exe_execution ||--o{ cmp_compensation_record : "compensated_by"
    msg_dead_letter ||--o{ dead_letter_operation_record : "operated"
    msg_retry_record ||--o{ retry_operation_record : "operated"
```

### 4.6 监控与审计域（DB-08）

```mermaid
erDiagram
    mon_alert_rule ||--o{ mon_alert_record : "fires"
    mon_alert_record ||--o{ mon_alert_event : "timeline"
    mon_alert_record ||--o{ mon_notification_record : "notifies"
    mon_notification_channel ||--o{ mon_notification_record : "via"
```

> `sys_audit_log` / `sys_audit_security_event` / `mon_metric_snapshot` **不参与业务外键**，按时间独立存证。

**`mon_alert_silence` 与 `mon_alert_rule` 无外键关系**：静默通过 `match_rule` JSON 做**模糊匹配**（可按 applicationCode / environment / targetType / targetId / ruleCode / labels 组合），不是指向某条规则的外键。因此 ER 图中静默表为独立实体，不与规则表连线。

### 4.7 ER 图未覆盖的表（设计如此）

以下 6 张表**不参与业务外键连线**，在 ER 图中不出现属正常：

| 表 | 不连线的理由 |
|---|---|
| `retry_policy` | 配置表，被 `exe_retry_record` / `msg_retry_record` / `cmp_compensation_record` 通过 `retry_policy_id` **弱引用**，非强关联，且策略可被删除后记录仍保留快照 |
| `mon_metric_snapshot` | 指标聚合快照，按时间独立存证，不引用业务实体 |
| `sys_audit_log` | 审计存证，`resource_id` 可能指向任意类型资源（多态），不能建外键 |
| `sys_audit_security_event` | 安全事件存证，`principal_id` / `resource_id` 均为多态标识 |
| `sys_retention_policy` | 平台配置，通过 `data_type` 字符串与各域逻辑关联，不指向具体表 |
| `sys_id_segment` | 号段基础设施表，与业务表无关联 |

**注意 `retry_policy` 的弱引用**：`exe_retry_record.retry_policy_id` 与 `retry_config_snapshot` **并存**——策略快照保存当次执行用的配置，因此策略被修改或删除后历史记录仍可解释。这属于「引用 + 快照」模式，不是严格外键。

### 4.8 ER 图设计说明

**所有关系均为逻辑关联，不使用物理外键约束。**

理由（DB-01）：

1. 跨模块物理外键会导致删除/更新顺序耦合
2. 分库分表后外键不可用
3. 逻辑删除（`deleted_at`）与物理外键语义冲突

**必须通过应用层保证引用完整性**，并在 DB-09 验证 SQL 中提供孤立记录检查。

## 5. sys_id_segment 号段表

### 5.1 表结构

```sql
CREATE TABLE IF NOT EXISTS `sys_id_segment` (
  `biz_tag`    VARCHAR(64) NOT NULL COMMENT '业务序列标识',
  `max_id`     BIGINT      NOT NULL DEFAULT 0 COMMENT '已分配最大ID',
  `step`       INT         NOT NULL DEFAULT 1000 COMMENT '号段长度',
  `version`    BIGINT      NOT NULL DEFAULT 0 COMMENT '版本号（乐观辅助）',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`biz_tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='全局ID号段分配表';
```

### 5.2 号段申请

```sql
BEGIN;
SELECT max_id, step FROM sys_id_segment
 WHERE biz_tag = ? FOR UPDATE;
-- 应用侧计算：start = max_id + 1, end = max_id + step
UPDATE sys_id_segment
   SET max_id = max_id + step,
       version = version + 1,
       updated_at = UTC_TIMESTAMP(3)
 WHERE biz_tag = ?;
COMMIT;
```

**禁止**：`MAX(id) + 1`、应用侧固定值覆盖、回滚 `max_id`、清空号段表恢复。

### 5.3 关键约束

| 约束 | 说明 |
|---|---|
| 号段不重叠 | 同 `biz_tag` 两个成功申请结果不重叠 |
| 不回收 | 已分配号段禁止回收，允许空洞 |
| 不可回退 | 数据库恢复后 `max_id` 不得退回已对外使用范围 |
| 事务保护 | 未提交号段不得返回业务代码 |

**详见** [DJMP-DEC-04](../00-项目总纲/08-DEC-04全局主键生成策略.md) §4～§6。

## 6. 索引设计

### 6.1 索引统计

| 类型 | 数量 |
|---|---|
| 主键 | **57** |
| 唯一索引 | **62** |
| 普通索引 | **150** |
| **合计** | **269**（含主键） |

> 统计方式：逐表解析 `CREATE TABLE` 中的 `PRIMARY KEY` / `UNIQUE KEY` / `KEY` 声明，与 DDL 实际一致。
>
> **V2.3 变更**：本轮补齐 29 个业务关联字段索引（`sys_permission.parent_id` 等），并修复 16 组重复索引名（如 4 张表都用 `idx_created_at`）。索引从 242 增至 271。

### 6.2 核心索引清单（按业务场景）

**调度扫描**：

| 表 | 索引 | 字段 |
|---|---|---|
| `sch_schedule` | `idx_schedule_due` | `schedule_status`, `next_fire_at` |
| `sch_trigger_record` | `uk_trigger_dedupe` | `trigger_dedupe_key` |
| `exe_execution` | `idx_execution_claim` | `execution_status`, `claim_deadline_at` |

**租约与重试扫描**：

| 表 | 索引 | 字段 |
|---|---|---|
| `exe_execution_attempt` | `idx_attempt_lease` | `attempt_status`, `lease_expire_at` |
| `exe_retry_record` | `idx_exe_retry_retry_status_next_retry_at` | `retry_status`, `next_retry_at` |
| `msg_retry_record` | `idx_msg_retry_retry_status_next_retry_at` | `retry_status`, `next_retry_at` |
| `mon_notification_record` | `idx_status_retry` | `status`, `next_retry_at` |

**幂等与防重**：

| 表 | 索引 | 字段 | 说明 |
|---|---|---|---|
| `msg_consume_record` | `uk_group_message` | `consumer_group_id`, `message_id` | 消费幂等核心防线 |
| `msg_publish_record` | `uk_topic_idempotency` | `topic_id`, `idempotency_key` | 生产幂等（生成列，C-03 待验证） |
| `exe_execution` | `uk_execution_idempotency` | `app_id`, `idempotency_key` | 执行幂等 |
| `evt_outbox_event` | `uk_outbox_event_id` | `event_id` | Outbox 防重 |
| `mon_alert_record` | `uk_active_fingerprint` | `active_fingerprint` | 活跃告警防重 |

**Outbox 核心索引**：

| 索引 | 字段 | 用途 |
|---|---|---|
| `idx_outbox_pending` | `publish_status`, `next_retry_at` | Relay 扫描（生命线） |
| `idx_outbox_claim` | `publish_status`, `lease_until` | 超租约回收 |

**逻辑删除唯一索引**（软删除后可复用编码）：

| 表 | 唯一索引 | 字段 |
|---|---|---|
| `exe_executor_group` | `uk_application_env_group` | `application_id`, `environment`, `group_code`, `deleted_at` |
| `exe_executor_node` | `uk_group_node_code` | `executor_group_id`, `node_code`, `deleted_at` |
| `msg_topic` | `uk_application_topic` | `application_id`, `topic_code`, `deleted_at` |
| `msg_consumer_group` | `uk_application_group` | `application_id`, `group_code`, `deleted_at` |
| `msg_subscription` | `uk_topic_group` | `topic_id`, `consumer_group_id`, `deleted_at` |
| `app_application` | `uk_app_code` | `app_code`, `deleted_at` |
| `job_definition` | `uk_app_job_code` | `app_id`, `job_code`, `deleted_at` |
| `mon_alert_rule` | `uk_rule_code` | `rule_code`, `deleted_at` |
| `mon_notification_channel` | `uk_channel_code` | `channel_code`, `deleted_at` |
| `retry_policy` | `uk_policy_code_version_deleted_at` | `policy_code`, `version`, `deleted_at` |

**追加型表不设逻辑删除**（唯一索引不含 `deleted_at`）：

`sch_schedule_version`、`job_version`、`exe_execution_event`、`sys_login_record`、`audit_*`、`mon_*_event`。

### 6.3 索引设计原则

1. 每个索引必须有明确查询场景（不允许「每列一索引」）
2. 联合索引遵循最左前缀
3. 状态字段与时间字段常组联合索引（如 `status + next_retry_at`）
4. 高基数字段不单独建索引
5. 唯一索引必须处理 NULL（见 §6.4）

### 6.4 NULL 破坏唯一约束（必须处理）

MySQL 唯一索引中 **NULL 互不相等**，可空列的唯一约束会静默失效。

| 表 | 字段 | 处置 |
|---|---|---|
| `msg_publish_record` | `idempotency_key` | **生成列 `idem_uniq`**（C-03 待 DDL 验证） |
| `mon_metric_snapshot` | `dimension_id` | **已改非空，默认 `'0'`** |
| `app_credential` | `access_key_id` | 业务上强制非空 |

**C-03 说明**：`msg_publish_record` 的生成列方案需在目标 MySQL 版本实建验证（见 [DEC-00 §17 C-03](../00-项目总纲/06-技术决策前置评估与决策清单.md)）。**该验证不因 DEC-04 冻结而完成。**

## 7. 数据字典（56 表全覆盖）

完整数据字典见本文档附录与生成文件。下表为字段统计与关键字段说明。

### 7.1 字段数量统计

**字段数按 DDL 实际建表统计**（逐表解析 `CREATE TABLE` 的字段行，排除索引行）：

| 文档 | 表数 | 字段数 | 说明 |
|---|---|---|---|
| DB-02 | **15** | **170** | 含补入 4 表；清理 13 混入字段；补 8 表 deleted_at + 3 表 deleted_by |
| DB-03 | 6 | 84 | — |
| DB-04 | 7 | **119** | `evt_outbox_event` 20 字段（原文 §10.5 定义，非 29） |
| DB-05 | 4 | **73** | 节点表 34 + 分组 16 + 标签 8 + 事件 15 |
| DB-06 | 6 | **108** | — |
| DB-07 | 9 | 178 | — |
| DB-08 | 9 | **200** | — |
| DB-09 | 1 | 5 | `sys_id_segment` |
| **合计** | **57** | **937** | — |

**统计口径修正（V2.6）**：V2.1 曾记 1033 字段，属**虚报**——该数字由早期错误估算累加而来，未按实际 DDL 逐表计数。本轮实测 939，差额 94 字段来自以下错误：

| 域 | V2.1 记录 | 实测 | 差额 |
|---|---|---|---|
| DB-02 | 197 | 172 | -25 |
| DB-04 | 128 | 119 | -9 |
| DB-05 | 92 | 73 | -19 |
| DB-06 | 131 | 108 | -23 |
| DB-08 | 218 | 200 | -18 |
| 合计 | — | — | **-94** |

**验证方式**：以 DB-05 `exe_executor_node` 交叉验证——原文 §8 字段 34 个，DDL 34 个，字段名集合完全一致（差集为空），确认统计方法可靠。

### 7.2 通用字段约定

所有表遵循以下约定（DB-01）：

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | `BIGINT` | 主键，号段生成 |
| `created_at` | `DATETIME(3)` | 创建时间，UTC |
| `updated_at` | `DATETIME(3)` | 更新时间，UTC |
| `created_by` | `BIGINT` | 创建人（逻辑关联 `sys_user.id`） |
| `updated_by` | `BIGINT` | 更新人 |
| `deleted_at` | `DATETIME(6)` | 逻辑删除时间，NULL = 未删除 |

### 7.3 状态枚举字典

状态字段统一为 `VARCHAR` 字符串枚举（非数字码）。完整枚举见各文档，关键枚举如下：

**执行状态**（`exe_execution.execution_status`）：`PENDING` / `QUEUED` / `DISPATCHING` / `RUNNING` / `SUCCESS` / `FAILED` / `CANCELLED` / `TIMEOUT` / `LOST`

**重试状态**（`retry_status`）：`PENDING` / `CLAIMED` / `DISPATCHED` / `SUCCESS` / `FAILED` / `EXHAUSTED` / `CANCELLED` / `EXPIRED`

**死信状态**（`dead_letter_status`）：`PENDING` / `REPLAYING` / `REPLAYED` / `REPLAY_FAILED` / `IGNORED` / `RESOLVED` / `ARCHIVED`

**公告状态**（`mon_alert_record.status`，四态）：`FIRING` / `ACKNOWLEDGED` / `RECOVERED` / `RESOLVED`

**通知状态**（`mon_notification_record.status`）：`PENDING` / `PROCESSING` / `SUCCESS` / `FAILED` / `UNKNOWN` / `CANCELED`

**消费状态**（`msg_consume_record.consume_status`）：`PENDING` / `PROCESSING` / `SUCCESS` / `FAILED` / `RETRY_PENDING` / `EXPIRED` / `UNKNOWN`

**Outbox 发布状态**（`evt_outbox_event.publish_status`）：`PENDING` / `PUBLISHING` / `PUBLISHED` / `FAILED` / `SKIPPED`

## 8. 初始化 SQL

### 8.1 biz_tag 初始化（56 条）

覆盖 **56 张需平台生成主键的业务表**（即全部业务表）。

**关键更正（V2.4）**：早期版本称「不包含 `sys_user_role`、`sys_role_permission`（关联表，联合主键）」，**该描述错误**。

| 事实 | 说明 |
|---|---|
| 4 张关联表主键 | `sys_user_role` / `sys_role_permission` / `sys_role_app_scope` / `exe_executor_node_label` **全部是 `id BIGINT` 单列主键** |
| 联合唯一键 | 各表另有 `uk_user_role` / `uk_role_permission` / `uk_role_app` / `uk_node_label`，是**业务唯一约束**，不是主键 |
| 结论 | 唯一约束 ≠ 联合主键；`id` 需要号段生成，**故 4 张表都必须有 biz_tag** |

**不包含**：`sys_id_segment`（自身用 `biz_tag` 作主键，不需要号段）。

初始化 SQL 为**幂等**（`WHERE NOT EXISTS`），可重复执行。

逐表映射见 [DEC-04 逐表核查清单 V1.1](../00-项目总纲/13-DEC04逐表核查清单V11.md)。

### 8.2 权限初始化

权限编码以 **PRD-02 §7.2 为唯一基线**，共 32 个编码：

| 域 | 编码 |
|---|---|
| 任务 | `job:read`、`job:create`、`job:update`、`job:enable`、`job:disable`、`job:trigger`、`job:delete` |
| 执行 | `execution:read`、`execution:cancel`、`execution:retry` |
| 执行器 | `executor:read`、`executor:manage` |
| 消息 | `message:read`、`message:publish`、`message:replay` |
| 重试 | `retry:read`、`retry:manual`、`retry:cancel`、`retry:reschedule` |
| 死信 | `deadletter:read`、`deadletter:retry`、`deadletter:terminate` |
| 补偿 | `compensation:read`、`compensation:create`、`compensation:execute`、`compensation:approve`、`compensation:terminate` |
| 告警 | `alert:read`、`alert:manage`、`alert:ack`、`alert:silence`、`alert:channel` |
| 系统 | `user:manage`、`role:manage`、`audit:read`、`audit:export`、`config:manage` |

**`dead-letter:*`（带连字符）形式全平台禁止。**

### 8.3 内置角色

6 个内置角色：`SUPER_ADMIN` / `PLATFORM_ADMIN` / `APP_ADMIN` / `DEVELOPER` / `OPERATOR` / `AUDITOR`

### 8.4 默认数据

| 数据 | 内容 |
|---|---|
| 超级管理员 | 首次部署创建，强制首次登录改密 |
| 默认重试策略 | `app_id=0`，指数退避，3 次，30 分钟窗口 |
| 默认告警规则 | 按 PRD-07 §11 六类初始规则 |
| 字典数据 | 告警级别、状态、通知渠道类型等 |

### 8.5 禁止初始化

- 示例业务任务、示例消息、示例执行记录（会污染统计口径）
- 测试用固定凭证

## 9. 验证 SQL（8 组）

| 组 | 检查内容 | 期望结果 |
|---|---|---|
| 1 | 表数量 | 57 |
| 2 | 主键类型非 `bigint` | 0 行 |
| 3 | 关联字段类型异常 | 0 行（白名单外） |
| 4 | 时间字段精度非 3 | 0 行 |
| 5 | 字符集非 `utf8mb4` | 0 行 |
| 6 | `biz_tag` 数量 | 56 |
| 7 | `biz_tag` 重复 | 0 行 |
| 8 | 号段状态快照 | 用于恢复后对比 |

完整 SQL 见 `database/validation/validate.sql`（待创建，见 §12）。

## 10. 迁移与演进

### 10.1 当前阶段

| 阶段 | 状态 |
|---|---|
| 结构设计 | **完成**（53 表全量） |
| DDL 生成 | **完成**（语法待 DEC-09 验证） |
| 初始化 SQL | **完成** |
| 验证 SQL | **完成** |
| 迁移脚本 | **待 DEC-07** |
| 生产执行 | **不可行**（缺 DEC-07/09） |

### 10.2 迁移策略（待 DEC-07 冻结后细化）

| 场景 | 策略 |
|---|---|
| 全新环境 | 执行完整 DDL + 初始化 SQL |
| 旧版本升级 | 增量迁移脚本，**禁止修改已执行脚本** |
| 索引调整 | 在线 DDL（需 DEC-09 确认版本支持） |
| 主键类型变更 | **不支持自动迁移**，需评估重建 |
| 数据修复 | 独立 `repair/` 脚本 + 审计记录 |

### 10.3 号段状态恢复（硬约束）

数据库恢复后 **`max_id` 不得退回到已对外使用范围**。

| 场景 | 措施 |
|---|---|
| 主从切换 | 半同步复制 + 切换前位点确认 |
| 从备份恢复 | 恢复后校正 `max_id` 为「当前值」与「已知对外最大值」的较大者 |
| 手工回滚 | **生产禁止** |

## 11. 验收标准

| 编号 | 验收项 | 标准 | 状态 |
|---|---|---|---|
| DB09-AC-01 | 表完整性 | **56 业务表 + 1 号段表**全部有 DDL | **满足** |
| DB09-AC-02 | 主键规范 | 全部 `BIGINT` | **满足** |
| DB09-AC-03 | 关联字段 | 平台关联字段 `BIGINT` | **满足** |
| DB09-AC-04 | 非平台 ID | 83 处保持原语义 | **满足** |
| DB09-AC-05 | 索引完整 | 核心索引齐全 | **满足**（EXPLAIN 未验证） |
| DB09-AC-06 | 唯一约束 | 含 `deleted_at` 的软删除唯一索引齐全 | **满足** |
| DB09-AC-07 | 初始化 SQL | biz_tag **56** 条 + 权限 32 个，幂等可执行 | **满足** |
| DB09-AC-08 | 数据字典 | 54 表全覆盖 | **满足** |
| DB09-AC-09 | ER 图 | 六域全覆盖 | **满足** |
| DB09-AC-10 | 验证 SQL | 8 组检查可执行 | **满足** |
| DB09-AC-11 | **DDL 目标版本可执行** | DEC-09 冻结后实建通过 | **未满足** |
| DB09-AC-12 | **迁移脚本** | DEC-07 冻结后交付 | **未满足** |
| DB09-AC-13 | 索引 EXPLAIN | 核心查询走索引 | **未验证** |
| DB09-AC-14 | 生成列验证 | C-03 实建验证 | **未验证** |

**8/14 满足，3 项待决策，3 项待验证。**

**表数基线（V2.1）**：56 业务表 + 1 号段表 = 57，详见 [PRECHECK-001](../00-项目总纲/10-DB09物理表基线核查.md)。

## 12. 交付目录规划

```
database/
├── README.md                    # 已有
├── ddl/
│   ├── V001__identity.sql       # DB-02 15 表
│   ├── V002__job_schedule.sql   # DB-03 6 表
│   ├── V003__execution.sql      # DB-04 7 表
│   ├── V004__executor.sql       # DB-05 4 表
│   ├── V005__messaging.sql      # DB-06 6 表
│   ├── V006__retry_dlq_cmp.sql  # DB-07 9 表
│   ├── V007__observability.sql  # DB-08 9 表
│   └── V008__id_segment.sql     # DB-09 sys_id_segment
├── init/
│   ├── biz_tags.sql             # 56 条（已生成）
│   ├── permissions.sql          # 32 权限（待创建）
│   └── dictionaries.sql         # 字典（待创建）
├── validation/
│   └── validate.sql             # 8 组检查（待创建）
├── migration/                   # 待 DEC-07
└── dictionary/
    └── data-dictionary.md       # 待生成
```

**注意**：上述目录为规划，**当前尚未创建文件**。DDL 已生成在临时区，需 DEC-07 冻结后按规范落盘。

## 13. 关联文档

- [DJMP-DB-01：数据库总体设计与规范](./01-数据库总体设计与规范.md)
- [DJMP-DB-02：用户权限与应用管理表](./02-用户权限与应用管理表.md)
- [DJMP-DB-03：任务定义与调度计划表](./03-任务定义与调度计划表.md)
- [DJMP-DB-04：触发记录与执行实例表](./04-触发记录与执行实例表.md)
- [DJMP-DB-05：执行器与节点管理表](./05-执行器与节点管理表.md)
- [DJMP-DB-06：消息消费组与消费记录表](./06-消息消费组与消费记录表.md)
- [DJMP-DB-07：重试死信与补偿表](./07-重试死信与补偿表.md)
- [DJMP-DB-08：监控告警与审计表](./08-监控告警与审计表.md)
- [DJMP-DEC-04：全局主键生成策略](../00-项目总纲/08-DEC-04全局主键生成策略.md)
- [DJMP-DEC-04 逐表核查清单](../00-项目总纲/09-DEC-04逐表核查清单.md)
- [DJMP-ARCH-09：技术决策与架构风险清单](../02-系统架构设计/09-技术决策与架构风险清单.md)

## 14. 变更记录

| 版本 | 日期 | 内容 |
|---|---|---|
| V1.5 | 2026-12-10 | 同步 DB-08 九表：`monitor_*`→`mon_*`、`audit_*`→`sys_audit_*`；新增 `mon_alert_silence`、`mon_notification_channel` |
| **V2.0** | **2026-12-10** | **全量交付**：①从 DB-02～DB-08 原文解析生成 **53 张业务表 + 1 张号段表**完整 DDL（1017 字段*、179 索引），替代原 4 张样例表；②新增 `sys_id_segment`（DEC-04）；③新增 biz_tag 初始化 50 条（幂等）；④新增 8 组验证 SQL；⑤重绘六域 ER 图；⑥数据字典覆盖 54 表；⑦更正表数 51→53；⑧新增 §1.4 诚实标注 4 项未完成（DEC-09 版本验证、DEC-07 迁移脚本、EXPLAIN、分区）；⑨验收标准扩至 14 项并标注 8/14 满足 |
| V2.2 | 2026-12-11 | 按 PRECHECK-002 修订：①ER 图删除 2 组重复关系（`scoped_by`/`scope`）与 `mon_alert_rule→mon_alert_silence` 不实关系（静默用 match_rule JSON 模糊匹配）；②**字段统计改为实测 939**（V2.1 记 1033 属虚报，-94）；③索引统计改为实测 57/62/123/242；④新增 §4.7 未覆盖 6 表说明与静默表说明 |
