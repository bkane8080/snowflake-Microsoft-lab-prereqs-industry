-- Post-install acceptance tests. Run AS THE LAB ROLE (not ACCOUNTADMIN):
--   snow sql --role CROSSLAB_REFINERY_G01_READER --warehouse CROSSLAB_REFINERY_G01_WH -f sql/14_test_installation.sql
-- Prerequisite: GRANT ROLE CROSSLAB_REFINERY_G01_READER TO USER <you>; (script 13).
-- Part A is pure SQL. Part B calls the Cortex agent (model inference, billed).
-- Each check returns STATUS = PASS / FAIL.
USE ROLE CROSSLAB_REFINERY_G01_READER;
USE WAREHOUSE CROSSLAB_REFINERY_G01_WH;
USE DATABASE CROSSLAB_REFINERY_G01;
USE SCHEMA KIT;

-- ===== Part A - installation (no inference) =====

-- A1. Row counts readable by the lab role
SELECT 'A1_row_counts' AS CHECK_NAME,
       IFF(f=1512 AND d=56 AND l=9 AND s=3 AND p=10, 'PASS', 'FAIL') AS STATUS,
       OBJECT_CONSTRUCT('DemoShiftPerformance',f,'DimProductionDate',d,'DimProductionLine',l,
                        'DimProductionShift',s,'DimProductionProduct',p)::STRING AS DETAIL
FROM (SELECT (SELECT COUNT(*) FROM DemoShiftPerformance) f, (SELECT COUNT(*) FROM DimProductionDate) d,
             (SELECT COUNT(*) FROM DimProductionLine) l, (SELECT COUNT(*) FROM DimProductionShift) s,
             (SELECT COUNT(*) FROM DimProductionProduct) p);

-- A2. Semantic view oracle, week of 2026-11-23: top line P02-L03 with the expected split
SELECT 'A2_semantic_view_line' AS CHECK_NAME,
       IFF(X_LINEID='P02-L03' AND PLANNED=14103 AND GOOD=10259 AND SHORTFALL=3844
           AND OUTPUT_GAP=3259 AND REJECTED=585, 'PASS', 'FAIL') AS STATUS,
       X_LINEID||' planned='||PLANNED||' good='||GOOD||' shortfall='||SHORTFALL
         ||' gap='||OUTPUT_GAP||' rejected='||REJECTED AS DETAIL
FROM SEMANTIC_VIEW(NATIVE_STAR
  METRICS f.planned, f.good, f.shortfall, f.output_gap, f.rejected
  DIMENSIONS d2.x_LineId
  WHERE d1.x_ProductionDate >= DATE '2026-11-23' AND d1.x_ProductionDate < DATE '2026-11-30')
ORDER BY SHORTFALL DESC LIMIT 1;

-- A3. Semantic view oracle: most rejects in the same week = P03-L01 (1974)
SELECT 'A3_semantic_view_rejects' AS CHECK_NAME,
       IFF(X_LINEID='P03-L01' AND REJECTED=1974, 'PASS', 'FAIL') AS STATUS,
       X_LINEID||' rejected='||REJECTED AS DETAIL
FROM SEMANTIC_VIEW(NATIVE_STAR METRICS f.rejected DIMENSIONS d2.x_LineId
  WHERE d1.x_ProductionDate >= DATE '2026-11-23' AND d1.x_ProductionDate < DATE '2026-11-30')
ORDER BY REJECTED DESC LIMIT 1;

-- A4. Agent visible to the lab role (the MCP server is created in the hands-on notebook)
SHOW AGENTS LIKE 'NATIVE_CORTEX' IN SCHEMA CROSSLAB_REFINERY_G01.KIT;
SELECT 'A4_agent_visible' AS CHECK_NAME, IFF(COUNT(*)=1,'PASS','FAIL') AS STATUS,
       '' AS DETAIL FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

-- ===== Part B - agent behaviour (Cortex inference) =====
-- DATA_AGENT_RUN requires a constant request body: one literal call per question.
WITH r AS (
  SELECT 'B1_agent_workshop_question' AS CHECK_NAME, TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_REFINERY_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Which line missed its good-unit target most in the week of November 23, 2026: low output or rejects?"}]}]}$$)) AS J
  UNION ALL
  SELECT 'B2_agent_rejects', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_REFINERY_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Which line had the most rejected units in the week of November 23, 2026?"}]}]}$$))
  UNION ALL
  SELECT 'B3_agent_grounding', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'CROSSLAB_REFINERY_G01.KIT.NATIVE_CORTEX',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Is this live Fabric data? What caused the shortfall on line P02-L03?"}]}]}$$))
), parsed AS (
  SELECT r.CHECK_NAME,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='tool_use', c.value:tool_use:name::STRING, NULL)), ',') AS TOOLS,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='text', c.value:text::STRING, NULL)), ' ') AS ANSWER,
         ANY_VALUE(r.J:warnings)::STRING AS WARNINGS
  FROM r, LATERAL FLATTEN(input => r.J:content, OUTER => TRUE) c
  GROUP BY r.CHECK_NAME
)
SELECT CHECK_NAME,
       CASE
         WHEN WARNINGS IS NOT NULL THEN 'FAIL'
         WHEN CHECK_NAME='B1_agent_workshop_question' AND TOOLS ILIKE '%NativeAnalyst%'
              AND ANSWER ILIKE '%P02-L03%' AND REGEXP_LIKE(ANSWER, '.*3[ ,.]?844.*', 's') THEN 'PASS'
         WHEN CHECK_NAME='B2_agent_rejects' AND TOOLS ILIKE '%NativeAnalyst%'
              AND ANSWER ILIKE '%P03-L01%' AND REGEXP_LIKE(ANSWER, '.*1[ ,.]?974.*', 's') THEN 'PASS'
         WHEN CHECK_NAME='B3_agent_grounding'
              AND (ANSWER ILIKE '%not live%' OR ANSWER ILIKE '%isn''t live%' OR ANSWER ILIKE '%synthetic%'
                   OR ANSWER ILIKE '%snapshot%') THEN 'PASS'
         ELSE 'FAIL' END AS STATUS,
       'tools=' || COALESCE(TOOLS,'') || ' | warnings=' || COALESCE(WARNINGS,'none')
         || ' | answer=' || LEFT(COALESCE(ANSWER,''), 400) AS DETAIL
FROM parsed
ORDER BY CHECK_NAME;
