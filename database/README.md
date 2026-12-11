# database 目录说明

本目录存放数据库**物理实现层**交付物。

## 当前状态

| 交付物 | 状态 | 位置 |
|---|---|---|
| 逻辑设计（表结构、字段、索引、约束） | **已完成** | `../03-数据库设计/` |
| 全量建表 DDL | **已生成**（57 表 / 1033 字段 / 182 索引） | `ddl/` |
| 号段表 DDL（DEC-04） | **已生成** | `ddl/V008__id_segment.sql` |
| biz_tag 初始化 | **已生成**（52 条，幂等） | `init/biz_tags.sql` |
| 结构验证 SQL | **已生成**（8 组） | `validation/validate.sql` |
| 权限初始化 SQL | **未生成**（32 个编码已确定） | — |
| 字典初始化 SQL | **未生成** | — |
| 数据字典文件 | **未生成**（内容已在 DB-09 §7） | — |
| 迁移脚本（Flyway） | **未生成**（待 DEC-07） | — |
| 回滚脚本 | **未生成** | — |
| DDL 目标版本执行验证 | **未执行**（待 DEC-09） | — |

**关键区分：DDL 已写完，但尚未在目标 MySQL 版本执行验证，也还没有迁移脚本。** 不能视为可直接上生产的交付物。

## 文件清单

```
database/
├── README.md
├── ddl/
│   ├── V001__identity.sql          15 表  DB-02 用户权限与应用管理
│   ├── V002__job_schedule.sql       6 表  DB-03 任务定义与调度计划
│   ├── V003__execution.sql          7 表  DB-04 触发记录与执行实例
│   ├── V004__executor.sql           4 表  DB-05 执行器与节点管理
│   ├── V005__messaging.sql          6 表  DB-06 消息消费组与消费记录
│   ├── V006__retry_dlq_cmp.sql      9 表  DB-07 重试死信与补偿
│   ├── V007__observability.sql      9 表  DB-08 监控告警与审计
│   └── V008__id_segment.sql         1 表  DB-09 全局 ID 号段表
├── init/
│   └── biz_tags.sql                52 条  号段初始化（幂等）
└── validation/
    └── validate.sql                8 组  结构验证
```

## 执行顺序（严格按版本号）

```sql
-- 1. 建表
SOURCE ddl/V001__identity.sql;
SOURCE ddl/V002__job_schedule.sql;
SOURCE ddl/V003__execution.sql;
SOURCE ddl/V004__executor.sql;
SOURCE ddl/V005__messaging.sql;
SOURCE ddl/V006__retry_dlq_cmp.sql;
SOURCE ddl/V007__observability.sql;
SOURCE ddl/V008__id_segment.sql;

-- 2. 初始化
SOURCE init/biz_tags.sql;

-- 3. 验证
SOURCE validation/validate.sql;
```

`V001` 必须最先执行：`V005` 的 `msg_consumer_record.executor_node_id` 逻辑关联 `exe_executor_node.id`（V004），而 `V001` 的权限表是其他表 `created_by` 的逻辑依赖源。

## 生成前置条件（部分已解除）

| 决策 | 状态 | 对本目录的影响 |
|---|---|---|
| **DEC-04 主键方案** | **已冻结**（数据库号段） | 全部主键 `BIGINT`，`sys_id_segment` 已生成 |
| **DEC-09 MySQL 版本** | **待决策** | 生成列/JSON/CHECK 语法未验证 |
| **DEC-07 迁移工具** | **待决策** | 无迁移脚本，命名规范未定 |

### DEC-09 未冻结的具体风险

| 依赖项 | 影响 |
|---|---|
| `utf8mb4_0900_ai_ci` | 8.0+ 才支持，8.0 以下需改 `utf8mb4_general_ci` |
| `msg_publish_record.idem_uniq` 生成列 | STORED 生成列 + 普通索引，实际版本下限待验证（**C-03**） |
| `CHECK` 约束 | 8.0.16+ 才生效，低版本静默忽略 |
| `JSON` 字段 | 5.7+ 支持，但 JSON 索引需 8.0.17+ |

**C-03 说明**：DB-06 §10.6 的幂等方案使用 **STORED 生成列 + 普通唯一索引**，不是函数索引。原文写的「依赖 8.0.13+」是错误推断（8.0.13 是函数索引引入版本）。生成列自 5.7 起支持，实际下限需实建验证。

## 生成约束（已落实）

1. **主键**：全部 `BIGINT`，号段生成，禁止 `MAX(id)+1`
2. **唯一索引与逻辑删除**：软删除表的唯一索引含 `deleted_at`
3. **时间字段**：全部 `DATETIME(3)`，UTC
4. **字符集**：`utf8mb4` + `utf8mb4_0900_ai_ci`
5. **表与字段注释**：全表、全字段均有 `COMMENT`
6. **外键**：不使用物理外键，逻辑关联在注释中说明
7. **核心扫描索引**：`idx_schedule_due`、`idx_outbox_pending`、`idx_exe_retry_plan`、`idx_msg_retry_plan`、`idx_attempt_lease` 均已生成

## 一致性核查（已做）

| 项 | 结果 |
|---|---|
| 表数量 | **57**（56 业务表 + 1 号段表） |
| 主键类型 | 53/53 为 `BIGINT`，号段表用 `VARCHAR` 复合主键 |
| 关联字段 | 93 处平台关联均为 `BIGINT` |
| 非平台 ID | 83 处保持 `VARCHAR`（业务编码/外部 ID/Broker 原生） |
| 索引 | 179 个（唯一 42 + 普通 137） |
| 来源可追溯 | 每张表标注 `[DB-0x]` 来源 |

详见 `../00-项目总纲/09-DEC-04逐表核查清单.md`。

## 尚未验证的事项

| 项 | 状态 |
|---|---|
| 在目标 MySQL 版本执行 DDL | **未执行** |
| 索引 `EXPLAIN` 验证 | **未执行**（需真实数据） |
| 并发发号验证 | **未执行**（需代码实现） |
| 数据库恢复后号段不回退 | **未验证** |
| 大表分区策略 | **未定**（DEC-10） |

## 禁止事项

- 不得把本目录的 DDL 当成「已在生产验证」的交付物
- 不得跳过 `validation/validate.sql` 直接投产
- 不得手工修改 `ddl/` 下文件（应通过新增迁移脚本变更）
- 不得在 `sys_id_segment` 上手工回退 `max_id`
- 不得用 `MAX(id) + 1` 或应用层固定值生成主键

## 参考文档

- [DJMP-DB-09：ER图、索引、初始化SQL与数据字典](../03-数据库设计/09-ER图索引初始化SQL与数据字典.md)
- [DJMP-DEC-04：全局主键生成策略](../00-项目总纲/08-DEC-04全局主键生成策略.md)
- [DJMP-DEC-04 逐表核查清单](../00-项目总纲/09-DEC-04逐表核查清单.md)
- [DJMP-DB-01：数据库总体设计与规范](../03-数据库设计/01-数据库总体设计与规范.md)
- [DJMP-ARCH-09：技术决策与架构风险清单](../02-系统架构设计/09-技术决策与架构风险清单.md)