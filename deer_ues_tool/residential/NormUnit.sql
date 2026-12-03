-- apply norm units from model data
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
  CASE 
    WHEN inputs.NormUnit = 'Cap-Tons' THEN normunit.Value * 0.0002843451
	  WHEN inputs.NormUnit = 'Area/Conditioned Total' THEN normunit.Value * 10.7639
	END AS "NumUnits",
  annual.VarName,
  annual.Value
FROM source.sim_metadata AS metadata

CROSS JOIN Inputs AS inputs

LEFT JOIN source.sim_data AS normunit
  ON normunit.simID = metadata.simID
  AND normunit.VarName = inputs.MeasureType

INNER JOIN source.sim_data AS annual
  ON annual.simID = metadata.simID;