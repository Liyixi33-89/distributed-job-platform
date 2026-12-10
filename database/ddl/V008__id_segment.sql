-- ============================================================
-- DJMP  全局ID号段表（DEC-04 已批准）
-- 来源：DJMP-DB-09 V2.0
-- ============================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------
-- sys_id_segment  全局ID号段分配表   [DEC-04]
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_id_segment` (
  `biz_tag`    VARCHAR(64) NOT NULL COMMENT '业务序列标识',
  `max_id`     BIGINT      NOT NULL DEFAULT 0 COMMENT '已分配最大ID',
  `step`       INT         NOT NULL DEFAULT 1000 COMMENT '号段长度',
  `version`    BIGINT      NOT NULL DEFAULT 0 COMMENT '版本号（乐观辅助）',
  `updated_at` DATETIME(3) NOT NULL COMMENT '更新时间',
  PRIMARY KEY (`biz_tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='全局ID号段分配表';
