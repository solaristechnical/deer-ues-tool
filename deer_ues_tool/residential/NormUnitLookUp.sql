-- applies norm units from lookup table
DROP TABLE IF EXISTS normunits_simdata;
CREATE TABLE normunits_simdata AS

SELECT
  metadata.simID,
  inputs.MeasureName,
  inputs.MeasureType,
  metadata.BldgLoc,
  metadata.BldgType,
  metadata.Story,
  metadata.BldgHVAC,
  metadata.BldgVint,
  metadata.TechGroup,
  metadata.TechType,
  metadata.TechID,
  inputs.NormUnit,
  NormUnits.Value AS "NumUnits",
  annual.VarName,
  annual.Value

FROM source.sim_metadata AS metadata

CROSS JOIN Inputs as inputs

JOIN NormUnits ON
  (NormUnits.MeasureType IS NULL OR inputs.MeasureType = NormUnits.MeasureType) AND
  (NormUnits.BldgType    IS NULL OR metadata.BldgType    = NormUnits.BldgType)    AND
  (NormUnits.BldgLoc     IS NULL OR metadata.BldgLoc     = NormUnits.BldgLoc)     AND
  (NormUnits.BldgVint    IS NULL OR metadata.BldgVint    = NormUnits.BldgVint)    AND
  inputs.NormUnit = NormUnits.NormUnit

INNER JOIN source.sim_data AS annual
  ON annual.simID = metadata.simID;