# database 目录说明

本目录存放数据库**物理实现层**交付物。当前状态：**骨架已建，内容待填充**。

## 当前状态（务必注意）

| 交付物 | 状态 |
|---|---|
| 逻辑设计（表结构、字段、索引、约束） | 已完成 → 见 `../03-数据库设计/` |
| 完整可执行 DDL | **未交付**（仅有 DB-09 的 4 张样例表） |
| 迁移脚本（Flyway / Liquibase） | **未交付** |
| 初始化数据（seed） | **未交付** |
| 回滚脚本 | **未交付** |
| 一致性核查报告 | **未交付** |

**不得将本目录的存在理解为数据库已可交付。**

## 生成前置条件

完整 DDL 的生成被以下未冻结决策阻塞（见 `../02-系统架构设计/09-技术决策与架构风险清单.md` §5.8）：

| 决策 | 阻塞的具体内容 |
|---|---|
| DEC-04 分布式 ID 方案 | 全部表的主键类型（BIGINT 雪花 / 号段 / UUIDv7） |
| DEC-09 MySQL 具体版本 | 生成列（`GENERATED ALWAYS AS`）、JSON 索引、函数索引可用性 |
| DEC-07 迁移工具 | 脚本命名规范（V001__xxx.sql）与目录结构 |
| DEC-08 ORM 方案 | 逻辑删除列实现方式、乐观锁列约定 |
| DEC-01 消息中间件 | `msg_consumer_offset` 的位点/分区字段语义 |
| DEC-03 执行器协议 | `exe_execution.claim_deadline_at` 默认值与超时链 |
| DEC-10 容量目标 | 大表分区键与分区策略 |

**以上七项中任何一项未冻结，生成的 DDL 都可能返工。** 尤其 DEC-04（主键类型）返工成本最高——全表重建。

## 目录规划（待创建）

```
database/
├── ddl/                     # 建表脚本（按数据域分版本）
│   ├── V001__identity.sql           # DB-02 用户/角色/权限
│   ├── V002__application.sql        # DB-02 应用/凭证/配置
│   ├── V003__system_management.sql  # DB-02 sys_config/字典/保留策略
│   ├── V004__job.sql                # DB-03 任务定义/参数/版本
│   ├── V005__scheduler.sql          # DB-03 调度计划/版本/历史
│   ├── V006__trigger_execution.sql  # DB-04 Trigger/Execution/Attempt/Result/Event/Log
│   ├── V007__outbox.sql             # DB-04 evt_outbox_event
│   ├── V008__executor.sql           # DB-05 分组/节点/标签/事件
│   ├── V009__messaging.sql          # DB-06 六表
│   ├── V010__recovery.sql           # DB-07 五表
│   └── V011__observability.sql      # DB-08 七表
├── migration/               # 增量变更脚本（V012+）
├── seed/                    # 初始化数据
├── rollback/                # 回滚脚本
├── verify/                  # 一致性核查与 EXPLAIN 验证脚本
└── README.md
```

## 生成时必须遵守的约束

1. **唯一索引与逻辑删除**：按 DB-05 V1.1 定版，`deleted_at`（DATETIME(6)）参与唯一索引，不使用 `deleted` 标志。
   - `exe_executor_group`：`(application_id, environment, group_code, deleted_at)`
   - `exe_executor_node`：`(executor_group_id, node_code, deleted_at)`、`(instance_id, deleted_at)`
   - `msg_topic`：`(application_id, topic_code, deleted_at)`
   - `msg_consumer_group`：`(application_id, group_code, deleted_at)`
   - `msg_subscription`：`(topic_id, consumer_group_id, deleted_at)`
2. **NULL 破坏唯一约束**：所有涉及可空列的唯一索引必须改为非空哨兵值或生成列，清单见 DB-09 §4.2。
3. **时间字段**：统一 `DATETIME(3)`，逻辑删除时间用 `DATETIME(6)`；全部 UTC。
4. **字符集**：`utf8mb4` + `utf8mb4_0900_ai_ci`（若目标版本不支持则统一替代方案，不得混用）。
5. **表与字段注释**：全部必填，中文描述业务语义。
6. **外键策略**：不使用物理外键（跨模块无外键），但须在每张表注释中说明逻辑关联目标。
7. **核心扫描索引**：`idx_schedule_due`、`idx_outbox_pending`、`idx_retry_plan`、`idx_lease_expire`、`idx_status_heartbeat` 五条不可省略。

## 一致性核查清单（生成后必做）

- [ ] 每张表的字段与 DB-01～DB-08 逐条比对，无遗漏无多余
- [ ] 唯一约束与 DB-09 §4 总表一致（含 `deleted_at`）
- [ ] 索引与 DB-09 §5 总表一致
- [ ] 状态枚举值与 DB-09 §7 数据字典一致
- [ ] 全部核心查询 SQL 已 `EXPLAIN` 验证并记录结论
- [ ] 初始化数据可重复执行（幂等）
- [ ] 迁移脚本可在空库一次建成
- [ ] 回滚脚本已在测试环境验证