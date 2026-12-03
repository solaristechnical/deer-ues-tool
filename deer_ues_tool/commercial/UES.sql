-- calculated unit energy savings

DROP TABLE IF EXISTS UES;
CREATE TABLE UES AS

SELECT
  UEC.OfferingID,
  UEC.MAT,
  UEC.BldgLoc,
  UEC.BldgType,
  UEC.BldgVint,
  UEC.BldgHVAC,
  UEC.PreTechID,
  UEC.StdTechID,
  UEC.MeasTechID,
  UEC.NormUnit,
  UEC.NumUnits,
  UEC.VarName,
  UEC.PreUECkW,
  UEC.PreUEC,
  UEC.StdUECkW,
  UEC.StdUEC,
  UEC.MeasUECkW,
  UEC.MeasUEC,
  UEC.PreUECkW    - UEC.MeasUECkW    AS "UESkW_1",
  UEC.PreUEC   - UEC.MeasUEC   AS "UES_1",
  UEC.StdUECkW    - UEC.MeasUECkW    AS "UESkW_2",
  UEC.StdUEC   - UEC.MeasUEC   AS "UES_2"

FROM UEC;