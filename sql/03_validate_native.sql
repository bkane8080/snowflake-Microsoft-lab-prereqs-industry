USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_REFINERY_G01_WH;
SELECT 'DemoShiftPerformance' AS table_name, COUNT(*) AS rows_read, 1512 AS expected_rows,
  COUNT(CASE WHEN ProductionDate IS NULL OR LineId IS NULL OR ShiftNumber IS NULL OR PlantId IS NULL OR ProductCode IS NULL OR PlannedUnits IS NULL OR ProducedUnits IS NULL OR RejectedUnits IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT ProductionDate, LineId, ShiftNumber FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance GROUP BY ProductionDate, LineId, ShiftNumber) k) AS duplicate_keys
FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance;

SELECT 'DimProductionDate' AS table_name, COUNT(*) AS rows_read, 56 AS expected_rows,
  COUNT(CASE WHEN ProductionDate IS NULL OR WeekStart IS NULL OR CalendarYear IS NULL OR MonthNumber IS NULL OR DayOfWeek IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT ProductionDate FROM CROSSLAB_REFINERY_G01.KIT.DimProductionDate GROUP BY ProductionDate) k) AS duplicate_keys
FROM CROSSLAB_REFINERY_G01.KIT.DimProductionDate;

SELECT 'DimProductionDate' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance f LEFT JOIN CROSSLAB_REFINERY_G01.KIT.DimProductionDate d ON f.ProductionDate = d.ProductionDate WHERE d.ProductionDate IS NULL;

SELECT 'DimProductionLine' AS table_name, COUNT(*) AS rows_read, 9 AS expected_rows,
  COUNT(CASE WHEN LineId IS NULL OR PlantId IS NULL OR LineNumber IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT LineId FROM CROSSLAB_REFINERY_G01.KIT.DimProductionLine GROUP BY LineId) k) AS duplicate_keys
FROM CROSSLAB_REFINERY_G01.KIT.DimProductionLine;

SELECT 'DimProductionLine' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance f LEFT JOIN CROSSLAB_REFINERY_G01.KIT.DimProductionLine d ON f.LineId = d.LineId WHERE d.LineId IS NULL OR f.PlantId IS DISTINCT FROM d.PlantId;

SELECT 'DimProductionShift' AS table_name, COUNT(*) AS rows_read, 3 AS expected_rows,
  COUNT(CASE WHEN ShiftNumber IS NULL OR ShiftLabel IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT ShiftNumber FROM CROSSLAB_REFINERY_G01.KIT.DimProductionShift GROUP BY ShiftNumber) k) AS duplicate_keys
FROM CROSSLAB_REFINERY_G01.KIT.DimProductionShift;

SELECT 'DimProductionShift' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance f LEFT JOIN CROSSLAB_REFINERY_G01.KIT.DimProductionShift d ON f.ShiftNumber = d.ShiftNumber WHERE d.ShiftNumber IS NULL;

SELECT 'DimProductionProduct' AS table_name, COUNT(*) AS rows_read, 10 AS expected_rows,
  COUNT(CASE WHEN ProductCode IS NULL OR ProductName IS NULL THEN 1 END) AS null_rows,
  COUNT(*) - (SELECT COUNT(*) FROM (SELECT ProductCode FROM CROSSLAB_REFINERY_G01.KIT.DimProductionProduct GROUP BY ProductCode) k) AS duplicate_keys
FROM CROSSLAB_REFINERY_G01.KIT.DimProductionProduct;

SELECT 'DimProductionProduct' AS dimension_name, COUNT(*) AS unmatched_fact_rows FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance f LEFT JOIN CROSSLAB_REFINERY_G01.KIT.DimProductionProduct d ON f.ProductCode = d.ProductCode WHERE d.ProductCode IS NULL;

-- Expected: {"line": "P02-L03", "planned": 14103, "good": 10259, "shortfall": 3844, "output_gap": 3259, "rejected": 585}
SELECT LineId AS line, SUM(PlannedUnits) AS planned,
       SUM(ProducedUnits - RejectedUnits) AS good,
       SUM(PlannedUnits - ProducedUnits + RejectedUnits) AS shortfall,
       SUM(PlannedUnits - ProducedUnits) AS output_gap, SUM(RejectedUnits) AS rejected
FROM CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance WHERE ProductionDate >= DATE '2026-11-23' AND ProductionDate < DATE '2026-11-30'
GROUP BY LineId HAVING SUM(PlannedUnits - ProducedUnits + RejectedUnits) > 0
ORDER BY shortfall DESC, LineId LIMIT 1;
