USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_REFINERY_G01_WH;
SHOW SEMANTIC VIEWS IN SCHEMA CROSSLAB_REFINERY_G01.KIT;
DESCRIBE AGENT CROSSLAB_REFINERY_G01.KIT.NATIVE_CORTEX;
-- Semantic-view oracle for the Industry question; expected top line P02-L03.
-- Expected: 14103 planned, 10259 good, 3844 shortfall, 3259 output gap, 585 rejected.
SELECT * FROM SEMANTIC_VIEW(
    CROSSLAB_REFINERY_G01.KIT.NATIVE_STAR
    METRICS f.planned, f.good, f.shortfall, f.output_gap, f.rejected
    DIMENSIONS d2.x_LineId
    WHERE d1.x_ProductionDate >= DATE '2026-11-23'
        AND d1.x_ProductionDate < DATE '2026-11-30'
)
ORDER BY shortfall DESC
LIMIT 3;
-- Then use the Snowsight agent playground under the participant role and compare to 03_validate_native.sql.
