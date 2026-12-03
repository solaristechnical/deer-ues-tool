-- calculates unit energy consumption
DROP TABLE IF EXISTS UEC;
CREATE TABLE UEC AS

WITH peak_results AS (
  SELECT
    simID,
    PeakDemand_kW AS Value
  FROM source.sim_deerpeak
  WHERE Version = 'CZ2025'
),

normunits AS (
  SELECT DISTINCT
    simID,
    NumUnits
  FROM normunits_simdata
),

peak_results_metadata AS (
  SELECT
    metadata.simID,
    metadata.BldgLoc,
    metadata.BldgType,
    metadata.BldgVint,
    metadata.BldgHVAC,
    metadata.Story,
    metadata.TechID,
    normunits.NumUnits,
    peak_results.Value
  FROM source.sim_metadata AS metadata

  LEFT JOIN normunits
    ON normunits.simID = metadata.simID

  INNER JOIN peak_results
    ON peak_results.simID = metadata.simID
),

peak_story AS (
  -- SFm
  SELECT
    peak1.TechID,
    peak1.BldgLoc,
    peak1.BldgType,
    peak1.BldgVint,
    peak1.BldgHVAC,
    0 AS Story,
    (
      (peak1.Value * (2 - numstor)) +
      (peak2.Value * (numstor - 1))
    ) / peak1.NumUnits AS Value
  FROM peak_results_metadata AS peak1

  JOIN peak_results_metadata AS peak2 ON
    peak1.TechID   = peak2.TechID   AND
    peak1.BldgLoc  = peak2.BldgLoc  AND
    peak1.BldgType = peak2.BldgType AND
    peak1.BldgVint = peak2.BldgVint AND
    peak1.BldgHVAC = peak2.BldgHVAC

  JOIN numstor ON
    numstor.BldgType = peak1.BldgType AND
    numstor.VintYear = peak1.BldgVint AND
    numstor.BldgLoc  = peak1.BldgLoc

  WHERE peak1.Story = 1
    AND peak2.Story = 2

  UNION

  -- DMo and MFm
  SELECT
    peak.TechID,
    peak.BldgLoc,
    peak.BldgType,
    peak.BldgVint,
    peak.BldgHVAC,
    peak.Story,
    peak.Value / peak.NumUnits AS Value
  FROM peak_results_metadata AS peak
  WHERE peak.Story = 0
)

SELECT
  Permutations.OfferingID,
  Permutations.MAT,
  Permutations.BldgLoc,
  Permutations.BldgType,
  Permutations.BldgVint,
  Permutations.BldgHVAC,
  Permutations.PreTechID,
  Permutations.StdTechID,
  Permutations.MeasTechID,
  meas.NormUnit AS "NormUnit",
  meas.NumUnits AS "NumUnits",
  meas.VarName AS "VarName",
  prekW.Value     AS "PreUECkW",
  pre.Value    AS "PreUEC",
  stdkW.Value     AS "StdUECkW",
  std.Value    AS "StdUEC",
  measkW.Value    AS "MeasUECkW",
  meas.Value   AS "MeasUEC"

FROM Permutations

-- pre-existing peak demand
LEFT JOIN peak_story AS prekW ON
  prekW.TechID   = Permutations.PreTechID AND
  prekW.BldgType = Permutations.BldgType  AND
  prekW.BldgVint = Permutations.BldgVint  AND
  prekW.BldgLoc  = Permutations.BldgLoc   AND
  prekW.BldgHVAC = Permutations.BldgHVAC  AND
  prekW.Story    = Permutations.Story
-- standard peak demand
LEFT JOIN peak_story AS stdkW ON
  stdkW.TechID   = Permutations.StdTechID AND
  stdkW.BldgType = Permutations.BldgType  AND
  stdkW.BldgVint = Permutations.BldgVint  AND
  stdkW.BldgLoc  = Permutations.BldgLoc   AND
  stdkW.BldgHVAC = Permutations.BldgHVAC  AND
  stdkW.Story    = Permutations.Story
-- standard annual results
-- measure peak demand
LEFT JOIN peak_story AS measkW ON
  measkW.TechID   = Permutations.MeasTechID AND
  measkW.BldgType = Permutations.BldgType   AND
  measkW.BldgVint = Permutations.BldgVint   AND
  measkW.BldgLoc  = Permutations.BldgLoc    AND
  measkW.BldgHVAC = Permutations.BldgHVAC   AND
  measkW.Story    = Permutations.Story
-- measure annual results
LEFT JOIN simdata_story AS meas ON
  meas.TechID   = Permutations.MeasTechID AND
  meas.BldgType = Permutations.BldgType   AND
  meas.BldgVint = Permutations.BldgVint   AND
  meas.BldgLoc  = Permutations.BldgLoc    AND
  meas.BldgHVAC = Permutations.BldgHVAC   AND
  meas.Story    = Permutations.Story
-- pre-existing annual results
LEFT JOIN simdata_story AS pre ON
  pre.TechID    = Permutations.PreTechID AND
  pre.BldgType  = Permutations.BldgType  AND
  pre.BldgVint  = Permutations.BldgVint  AND
  pre.BldgLoc   = Permutations.BldgLoc   AND
  pre.BldgHVAC  = Permutations.BldgHVAC  AND
  pre.Story     = Permutations.Story      AND
  pre.VarName   = meas.VarName
-- standard annual results
LEFT JOIN simdata_story AS std ON
  std.TechID    = Permutations.StdTechID AND
  std.BldgType  = Permutations.BldgType  AND
  std.BldgVint  = Permutations.BldgVint  AND
  std.BldgLoc   = Permutations.BldgLoc   AND
  std.BldgHVAC  = Permutations.BldgHVAC  AND
  std.Story     = Permutations.Story      AND
  std.VarName   = meas.VarName

GROUP BY
  Permutations.OfferingID,
  Permutations.MAT,
  Permutations.BldgLoc,
  Permutations.BldgType,
  Permutations.BldgVint,
  Permutations.BldgHVAC,
  meas.VarName
 
ORDER BY 
  Permutations.OfferingID,
  Permutations.BldgLoc,
  Permutations.BldgType,
  Permutations.BldgHVAC,
  Permutations.BldgVint,
  meas.VarName;