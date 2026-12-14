USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_REFINERY_G01_WH;
CREATE AGENT CROSSLAB_REFINERY_G01.KIT.NATIVE_CORTEX
  COMMENT = 'CrossLab Refinery native synthetic snapshot only'
  PROFILE = '{"display_name":"CrossLab Industry (Refinery)"}'
  FROM SPECIFICATION $$
models:
  orchestration: auto
orchestration:
  tool_not_accessible: reject
  budget:
    seconds: 60
    tokens: 8000
instructions:
  orchestration: "Use NativeAnalyst for all workshop numbers. Good equals produced minus rejected. Split shortfall into output gap plus rejects; do not infer root cause."
  response: "Report period, units and sources. Explain these are synthetic snapshots. Do not claim live access."
  sample_questions:
    - question: "Which line missed its good-unit target most in the week of November 23, 2026: low output or rejects?"
    - question: "Which line had the most rejected units in the week of November 23, 2026?"
    - question: "Compare planned and good units by plant for the week of November 23, 2026."
    - question: "Show the daily shortfall of line P02-L03 by shift in the week of November 23, 2026."
    - question: "Is this live Fabric data? What caused the shortfall on line P02-L03?"
tools:
  - tool_spec:
      name: NativeAnalyst
      type: cortex_analyst_text_to_sql
      description: "Query the native synthetic Refinery star."
tool_resources:
  NativeAnalyst:
    semantic_view: "CROSSLAB_REFINERY_G01.KIT.NATIVE_STAR"
    execution_environment:
      type: warehouse
      warehouse: "CROSSLAB_REFINERY_G01_WH"
      query_timeout: 60
$$;
