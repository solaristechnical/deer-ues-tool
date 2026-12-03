-- applies res building weights to savings
DROP TABLE IF EXISTS UES_Wts;
CREATE TABLE UES_Wts AS

SELECT
  UES.OfferingID,
  UES.MAT,
  UES.BldgLoc,
  UES.BldgType,
  UES.BldgVint,
  UES.BldgHVAC,
  UES.PreTechID,
  UES.StdTechID,
  UES.MeasTechID,
  sum_bldg AS "wt_bldg",
  UES.NormUnit,
  UES.NumUnits     * sum_bldg AS "NumUnits",
  UES.VarName,
  UES.PreUECkW     * sum_bldg AS "PreUECkW",
  UES.PreUEC    * sum_bldg AS "PreUEC",
  UES.StdUECkW     * sum_bldg AS "StdUECkW",
  UES.StdUEC    * sum_bldg AS "StdUEC",
  UES.MeasUECkW    * sum_bldg AS "MeasUECkW",
  UES.MeasUEC   * sum_bldg AS "MeasUEC",
  UES.UESkW_1      * sum_bldg AS "UESkW_1",
  UES.UES_1     * sum_bldg AS "UES_1",
  UES.UESkW_2      * sum_bldg AS "UESkW_2",
  UES.UES_2     * sum_bldg AS "UES_2"

FROM UES

INNER JOIN wts_res_bldg ON 
  wts_res_bldg."bldgtype" = UES."BldgType" AND 
  wts_res_bldg."era"      = UES."BldgVint" AND
  wts_res_bldg."bldgloc"  = UES."BldgLoc"

ORDER BY 
  UES."OfferingID",
  UES."BldgLoc",
  UES."BldgVint",
  UES."BldgHVAC";