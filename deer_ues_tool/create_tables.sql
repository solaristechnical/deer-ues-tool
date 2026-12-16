CREATE TABLE sim_metadata (
    simID TEXT PRIMARY KEY,
    "File Name" TEXT,
    BldgLoc TEXT,
    BldgType TEXT,
    Story TEXT,
    BldgHVAC TEXT,
    BldgVint TEXT,
    TechGroup TEXT,
    TechType TEXT,
    TechID TEXT,
    Cohort TEXT,
    "Case" TEXT
);

CREATE TABLE sim_data (
    simID TEXT NOT NULL,
    VarName TEXT NOT NULL,
    Value REAL,
    PRIMARY KEY (simID, VarName)
);

CREATE TABLE sim_deerpeak (
    simID TEXT NOT NULL,
    VarName TEXT NOT NULL,
    Version TEXT NOT NULL,
    PeakDemand_kW REAL,
    PRIMARY KEY (simID, VarName, Version)
);

CREATE TABLE sim_hourly (
    SimID TEXT NOT NULL,
    VarName TEXT NOT NULL,
    VarVal BLOB,
    PRIMARY KEY (SimID, VarName)
);

CREATE TABLE result_sizing_agg (
    simID TEXT NOT NULL,
    ResultName TEXT NOT NULL,
    Units TEXT NOT NULL,
    Value REAL,
    PRIMARY KEY (simID, ResultName, Units)
);