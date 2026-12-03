-- inserts Res building type rows
DELETE FROM UES WHERE "BldgType" = 'Res';
INSERT INTO UES

SELECT
  OfferingID,
  MAT,
  BldgLoc,
  'Res' AS "BldgType",
  BldgVint,
  BldgHVAC,
  PreTechID,
  StdTechID,
  MeasTechID,
  NormUnit,
  (SUM(NumUnits)     / SUM(wt_bldg)) AS "NumUnits",
  VarName,
  (SUM(PreUECkW)     / SUM(wt_bldg)) AS "PreUECkW",
  (SUM(PreUEC)    / SUM(wt_bldg)) AS "PreUEC",
  (SUM(StdUECkW)     / SUM(wt_bldg)) AS "StdUECkW",
  (SUM(StdUEC)    / SUM(wt_bldg)) AS "StdUEC",
  (SUM(MeasUECkW)    / SUM(wt_bldg)) AS "MeasUECkW",
  (SUM(MeasUEC)   / SUM(wt_bldg)) AS "MeasUEC",
  (SUM(UESkW_1)      / SUM(wt_bldg)) AS "UESkW_1",
  (SUM(UES_1)     / SUM(wt_bldg)) AS "UES_1",
  (SUM(UESkW_2)      / SUM(wt_bldg)) AS "UESkW_2",
  (SUM(UES_2)     / SUM(wt_bldg)) AS "UES_2"

FROM UES_Wts

GROUP BY
  OfferingID,
  BldgLoc,
  BldgVint,
  BldgHVAC,
  NormUnit,
  VarName

ORDER BY 
  OfferingID,
  BldgLoc,
  BldgVint,
  BldgHVAC;
