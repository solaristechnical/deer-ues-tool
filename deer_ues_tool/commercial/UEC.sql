-- calculates unit energy consumption
DROP TABLE IF EXISTS UEC;
CREATE TABLE UEC AS

WITH annual_results AS (
    SELECT
        simID,
        VarName,
        CAST(Value AS REAL) AS Value
    FROM source.sim_data
),

peak_results AS (
    SELECT
        simID,
        CAST(PeakDemand_kW AS REAL) AS Value
    FROM source.sim_deerpeak
    WHERE Version = 'CZ2025'
),

results AS (
    SELECT
        sim_metadata.simID,
        sim_metadata.BldgLoc,
        sim_metadata.BldgType,
        sim_metadata.BldgVint,
        sim_metadata.BldgHVAC,
        sim_metadata.TechID,
        normunits_simdata.NormUnit,
        normunits_simdata.NumUnits,
        annual_results.VarName,
        annual_results.Value
    FROM source.sim_metadata

    LEFT JOIN normunits_simdata
        ON normunits_simdata.simID = sim_metadata.simID

    INNER JOIN annual_results
        ON annual_results.simID = sim_metadata.simID
),

peak_results_metadata AS (
    SELECT
        sim_metadata.simID,
        sim_metadata.BldgLoc,
        sim_metadata.BldgType,
        sim_metadata.BldgVint,
        sim_metadata.BldgHVAC,
        sim_metadata.TechID,
        peak_results.Value
    FROM source.sim_metadata

    INNER JOIN peak_results
        ON peak_results.simID = sim_metadata.simID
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

    prekW.Value / meas.NumUnits AS "PreUECkW",
    pre.Value   / meas.NumUnits AS "PreUEC",

    stdkW.Value / meas.NumUnits AS "StdUECkW",
    std.Value   / meas.NumUnits AS "StdUEC",

    measkW.Value / meas.NumUnits AS "MeasUECkW",
    meas.Value   / meas.NumUnits AS "MeasUEC"

FROM Permutations

-- measure annual results
LEFT JOIN results AS meas ON
    meas."TechID"   = Permutations."MeasTechID" AND
    meas."BldgType" = Permutations."BldgType"   AND
    meas."BldgVint" = Permutations."BldgVint"   AND
    meas."BldgLoc"  = Permutations."BldgLoc"    AND
    meas."BldgHVAC" = Permutations."BldgHVAC"

-- pre-existing annual results for the same parameter
LEFT JOIN results AS pre ON
    pre."TechID"    = Permutations."PreTechID" AND
    pre."BldgType"  = Permutations."BldgType"  AND
    pre."BldgVint"  = Permutations."BldgVint"  AND
    pre."BldgLoc"   = Permutations."BldgLoc"   AND
    pre."BldgHVAC"  = Permutations."BldgHVAC"  AND
    pre."VarName"   = meas."VarName"

-- standard annual results for the same parameter
LEFT JOIN results AS std ON
    std."TechID"    = Permutations."StdTechID" AND
    std."BldgType"  = Permutations."BldgType"  AND
    std."BldgVint"  = Permutations."BldgVint"  AND
    std."BldgLoc"   = Permutations."BldgLoc"   AND
    std."BldgHVAC"  = Permutations."BldgHVAC"  AND
    std."VarName"   = meas."VarName"

-- measure peak demand
LEFT JOIN peak_results_metadata AS measkW ON
    measkW."TechID"   = Permutations."MeasTechID" AND
    measkW."BldgType" = Permutations."BldgType"   AND
    measkW."BldgVint" = Permutations."BldgVint"   AND
    measkW."BldgLoc"  = Permutations."BldgLoc"    AND
    measkW."BldgHVAC" = Permutations."BldgHVAC"

-- pre-existing peak demand
LEFT JOIN peak_results_metadata AS prekW ON
    prekW."TechID"    = Permutations."PreTechID" AND
    prekW."BldgType"  = Permutations."BldgType"  AND
    prekW."BldgVint"  = Permutations."BldgVint"  AND
    prekW."BldgLoc"   = Permutations."BldgLoc"   AND
    prekW."BldgHVAC"  = Permutations."BldgHVAC"

-- standard peak demand
LEFT JOIN peak_results_metadata AS stdkW ON
    stdkW."TechID"    = Permutations."StdTechID" AND
    stdkW."BldgType"  = Permutations."BldgType"  AND
    stdkW."BldgVint"  = Permutations."BldgVint"  AND
    stdkW."BldgLoc"   = Permutations."BldgLoc"   AND
    stdkW."BldgHVAC"  = Permutations."BldgHVAC"

ORDER BY
    Permutations.OfferingID,
    Permutations.BldgLoc,
    Permutations.BldgType,
    Permutations.BldgHVAC,
    Permutations.BldgVint,
    meas.VarName;