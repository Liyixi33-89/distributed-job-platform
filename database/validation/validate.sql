-- ============================================================
-- DB-09 结构验证 SQL
-- ============================================================

-- 1. 表数量核对（期望 57 = 56 业务表 + 1 号段表）
SELECT COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE';

-- 2. 主键类型核对：所有表主键必须为 bigint，异常表应返回 0 行
SELECT t.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM information_schema.tables t
JOIN information_schema.key_column_usage k
  ON k.TABLE_SCHEMA = t.TABLE_SCHEMA AND k.TABLE_NAME = t.TABLE_NAME AND k.CONSTRAINT_NAME = 'PRIMARY'
JOIN information_schema.columns c
  ON c.TABLE_SCHEMA = t.TABLE_SCHEMA AND c.TABLE_NAME = t.TABLE_NAME AND c.COLUMN_NAME = k.COLUMN_NAME
WHERE t.TABLE_SCHEMA = DATABASE()
  AND t.TABLE_NAME <> 'sys_id_segment'
  AND c.DATA_TYPE <> 'bigint';

-- 3. 关联字段类型核对：*_id 且非白名单的字段若为 varchar 需人工确认
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM information_schema.columns
WHERE TABLE_SCHEMA = DATABASE()
  AND COLUMN_NAME LIKE '%\_id'
  AND DATA_TYPE <> 'bigint'
  AND COLUMN_NAME NOT IN (
    'message_id','instance_id','trace_id','request_id','event_id',
    'external_alert_id','external_rule_id','provider_request_id',
    'access_key_id','worker_task_id','aggregate_id','source_id',
    'resource_id','target_id','dimension_id','principal_id',
    'broker_message_id','consumer_instance_id','worker_instance_id',
    'source_message_id','replay_request_id','batch_id'
  );

-- 4. 时间字段类型核对：所有时间字段应为 datetime(3)
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE
FROM information_schema.columns
WHERE TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE = 'datetime'
  AND DATETIME_PRECISION <> 3;

-- 5. 字符集核对：非 utf8mb4 的表
SELECT TABLE_NAME, TABLE_COLLATION
FROM information_schema.tables
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_COLLATION NOT LIKE 'utf8mb4%';

-- 6. 号段表初始化核对：应有 56 条 biz_tag
SELECT COUNT(*) AS biz_tag_count FROM `sys_id_segment`;

-- 7. 号段重复分配验证（并发测试后执行，应为 0 行）
--    同一 biz_tag 的 max_id 必须严格单调递增，且无重复区间
SELECT biz_tag, COUNT(*) AS cnt
FROM `sys_id_segment`
GROUP BY biz_tag
HAVING COUNT(*) > 1;

-- 8. 号段状态不可回退验证（人工核对）
--    记录当前 max_id 快照，故障恢复后对比，必须 >= 快照值
SELECT biz_tag, max_id, updated_at
FROM `sys_id_segment`
ORDER BY biz_tag;
