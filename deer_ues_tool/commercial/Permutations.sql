-- creates permutations based on the available offering IDs
DROP TABLE IF EXISTS Permutations;
CREATE TABLE Permutations AS 

SELECT DISTINCT
  MeasDef.OfferingID,
  MeasDef.MAT,
  metadata.BldgLoc,
  metadata.BldgType,
  metdata.BldgVint,
  metdata.BldgHVAC,
  MeasDef.PreTechID,
  MeasDef.StdTechID,
  MeasDef.MeasTechID

FROM MeasDef

INNER JOIN source.sim_metadata AS metadata
    ON metadata.BldgHVAC = MeasDef.BldgHVAC
   AND metadata.BldgVint = MeasDef.BldgVint;



