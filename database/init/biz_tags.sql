-- ============================================================
-- DJMP  biz_tag 初始化（幂等）
-- 来源：DJMP-DB-09 V2.4 / DEC-04 逐表核查 V1.1（56 张 id 单列主键表全部需要号段）
-- 说明：全部 56 张业务表均为 id BIGINT 单列主键（含关联表），统一由号段生成；
--      关联表另有联合唯一键 uk_* 保证业务唯一性，但不替代主键
-- ============================================================

INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'app_application', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'app_application');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'app_config', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'app_config');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'app_credential', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'app_credential');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'cmp_compensation_attempt', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'cmp_compensation_attempt');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'cmp_compensation_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'cmp_compensation_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'cmp_compensation_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'cmp_compensation_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'dead_letter_operation_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'dead_letter_operation_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'evt_outbox_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'evt_outbox_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_execution', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_execution');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_execution_attempt', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_execution_attempt');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_execution_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_execution_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_execution_log', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_execution_log');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_execution_result', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_execution_result');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_executor_group', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_executor_group');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_executor_node', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_executor_node');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_executor_node_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_executor_node_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_retry_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_retry_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'job_definition', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'job_definition');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'job_parameter', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'job_parameter');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'job_version', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'job_version');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_alert_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_alert_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_alert_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_alert_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_alert_rule', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_alert_rule');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_alert_silence', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_alert_silence');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_metric_snapshot', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_metric_snapshot');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_notification_channel', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_notification_channel');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'mon_notification_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'mon_notification_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_consume_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_consume_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_consumer_group', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_consumer_group');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_consumer_offset', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_consumer_offset');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_dead_letter', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_dead_letter');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_publish_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_publish_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_retry_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_retry_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_subscription', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_subscription');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'msg_topic', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'msg_topic');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'retry_operation_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'retry_operation_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'retry_policy', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'retry_policy');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sch_schedule', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sch_schedule');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sch_schedule_history', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sch_schedule_history');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sch_schedule_version', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sch_schedule_version');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sch_trigger_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sch_trigger_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_audit_log', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_audit_log');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_audit_security_event', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_audit_security_event');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_config', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_config');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_config_history', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_config_history');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_dictionary_item', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_dictionary_item');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_dictionary_type', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_dictionary_type');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_login_record', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_login_record');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_permission', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_permission');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_retention_policy', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_retention_policy');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_role', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_role');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_user', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_user');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_user_role', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_user_role');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_role_permission', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_role_permission');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'sys_role_app_scope', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'sys_role_app_scope');
INSERT INTO `sys_id_segment` (`biz_tag`, `max_id`, `step`, `version`, `updated_at`)
SELECT 'exe_executor_node_label', 0, 1000, 0, UTC_TIMESTAMP(3) FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `sys_id_segment` WHERE `biz_tag` = 'exe_executor_node_label');
