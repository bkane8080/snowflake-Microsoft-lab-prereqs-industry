USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CROSSLAB_REFINERY_G01_WH;
CREATE SEMANTIC VIEW CROSSLAB_REFINERY_G01.KIT.NATIVE_STAR
TABLES (
  f AS CROSSLAB_REFINERY_G01.KIT.DemoShiftPerformance PRIMARY KEY (ProductionDate, LineId, ShiftNumber),
  d1 AS CROSSLAB_REFINERY_G01.KIT.DimProductionDate PRIMARY KEY (ProductionDate),
  d2 AS CROSSLAB_REFINERY_G01.KIT.DimProductionLine PRIMARY KEY (LineId),
  d3 AS CROSSLAB_REFINERY_G01.KIT.DimProductionShift PRIMARY KEY (ShiftNumber),
  d4 AS CROSSLAB_REFINERY_G01.KIT.DimProductionProduct PRIMARY KEY (ProductCode)
)
RELATIONSHIPS (
  f (ProductionDate) REFERENCES d1 (ProductionDate),
  f (LineId) REFERENCES d2 (LineId),
  f (ShiftNumber) REFERENCES d3 (ShiftNumber),
  f (ProductCode) REFERENCES d4 (ProductCode)
)
DIMENSIONS (
  d1.x_ProductionDate AS d1.ProductionDate,
  d1.x_WeekStart AS d1.WeekStart,
  d1.x_CalendarYear AS d1.CalendarYear,
  d1.x_MonthNumber AS d1.MonthNumber,
  d1.x_DayOfWeek AS d1.DayOfWeek,
  d2.x_LineId AS d2.LineId,
  d2.x_PlantId AS d2.PlantId,
  d2.x_LineNumber AS d2.LineNumber,
  d3.x_ShiftNumber AS d3.ShiftNumber,
  d3.x_ShiftLabel AS d3.ShiftLabel,
  d4.x_ProductCode AS d4.ProductCode,
  d4.x_ProductName AS d4.ProductName
)
METRICS (
  f.planned AS SUM(PlannedUnits),
  f.produced AS SUM(ProducedUnits),
  f.rejected AS SUM(RejectedUnits),
  f.good AS SUM(ProducedUnits - RejectedUnits),
  f.shortfall AS SUM(PlannedUnits - ProducedUnits + RejectedUnits),
  f.output_gap AS SUM(PlannedUnits - ProducedUnits)
)
COMMENT = 'Native synthetic CrossLab reference; not live Fabric data'
AI_SQL_GENERATION 'Good equals produced minus rejected. Split shortfall into output gap plus rejects; do not infer root cause.';
