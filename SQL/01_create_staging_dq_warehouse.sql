USE HealthcareIoT;
GO

/* ============================================================================
   Healthcare IoT BI Project
   01 - Create Clean Staging, DQ Audit, and Dimensional Warehouse Tables
   ============================================================================ */

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'raw') EXEC('CREATE SCHEMA raw');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'staging') EXEC('CREATE SCHEMA staging');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dq') EXEC('CREATE SCHEMA dq');
GO

/* ----------------------------------------------------------------------------
   Drop Warehouse Facts & Dimensions (in FK order) if recreating
   ---------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.FactVitalReadings', 'U') IS NOT NULL DROP TABLE dbo.FactVitalReadings;
IF OBJECT_ID('dbo.FactDeviceStatusEvents', 'U') IS NOT NULL DROP TABLE dbo.FactDeviceStatusEvents;
IF OBJECT_ID('dbo.DimAssignment', 'U') IS NOT NULL DROP TABLE dbo.DimAssignment;
IF OBJECT_ID('dbo.DimPatient', 'U') IS NOT NULL DROP TABLE dbo.DimPatient;
IF OBJECT_ID('dbo.DimDevice', 'U') IS NOT NULL DROP TABLE dbo.DimDevice;
IF OBJECT_ID('dbo.DimWard', 'U') IS NOT NULL DROP TABLE dbo.DimWard;
IF OBJECT_ID('dbo.DimDateTime', 'U') IS NOT NULL DROP TABLE dbo.DimDateTime;
GO

/* ----------------------------------------------------------------------------
   Clean Staging Reference Tables
   ---------------------------------------------------------------------------- */
IF OBJECT_ID('staging.DeviceAssignments_Clean', 'U') IS NOT NULL DROP TABLE staging.DeviceAssignments_Clean;
IF OBJECT_ID('staging.Patients_Clean', 'U') IS NOT NULL DROP TABLE staging.Patients_Clean;
IF OBJECT_ID('staging.Devices_Clean', 'U') IS NOT NULL DROP TABLE staging.Devices_Clean;
IF OBJECT_ID('staging.Wards_Clean', 'U') IS NOT NULL DROP TABLE staging.Wards_Clean;
GO

CREATE TABLE staging.Patients_Clean (
    patient_id        NVARCHAR(50)  NOT NULL PRIMARY KEY,
    age               INT           NULL,
    gender            NVARCHAR(20)  NOT NULL,
    blood_type        NVARCHAR(10)  NULL,
    city              NVARCHAR(100) NULL,
    registration_date DATE          NOT NULL,
    dq_flag           BIT           NOT NULL DEFAULT 0,
    dq_issue_summary  NVARCHAR(250) NULL
);

CREATE TABLE staging.Devices_Clean (
    device_id         NVARCHAR(50)  NOT NULL PRIMARY KEY,
    device_type       NVARCHAR(50)  NOT NULL,
    manufacturer      NVARCHAR(100) NULL,
    model             NVARCHAR(100) NULL,
    firmware_version  NVARCHAR(50)  NULL,
    purchase_date     DATE          NULL,
    dq_flag           BIT           NOT NULL DEFAULT 0,
    dq_issue_summary  NVARCHAR(250) NULL
);

CREATE TABLE staging.Wards_Clean (
    ward_id           NVARCHAR(50)  NOT NULL PRIMARY KEY,
    ward_name         NVARCHAR(100) NOT NULL,
    department        NVARCHAR(100) NOT NULL,
    floor_number      INT           NOT NULL,
    bed_capacity      INT           NOT NULL,
    dq_flag           BIT           NOT NULL DEFAULT 0,
    dq_issue_summary  NVARCHAR(250) NULL
);

CREATE TABLE staging.DeviceAssignments_Clean (
    assignment_id     NVARCHAR(50)  NOT NULL PRIMARY KEY,
    patient_id        NVARCHAR(50)  NOT NULL,
    device_id         NVARCHAR(50)  NOT NULL,
    ward_id           NVARCHAR(50)  NOT NULL,
    start_time        NVARCHAR(100) NOT NULL,
    end_time          NVARCHAR(100) NOT NULL,
    start_time_utc    DATETIME2(0)  NOT NULL,
    end_time_utc      DATETIME2(0)  NOT NULL
);
GO

/* ----------------------------------------------------------------------------
   DQ Validation Issues (for accepted-with-flag / standardized attributes)
   and Load Audit Reconciliation Table
   ---------------------------------------------------------------------------- */
IF OBJECT_ID('dq.ValidationIssues', 'U') IS NOT NULL DROP TABLE dq.ValidationIssues;
CREATE TABLE dq.ValidationIssues (
    issue_id         BIGINT IDENTITY(1,1) PRIMARY KEY,
    source_dataset   NVARCHAR(100) NOT NULL,
    source_key       NVARCHAR(100) NULL,
    field_name       NVARCHAR(100) NOT NULL,
    issue_type       NVARCHAR(200) NOT NULL,
    raw_value        NVARCHAR(500) NULL,
    cleaned_value    NVARCHAR(500) NULL,
    disposition      NVARCHAR(50)  NOT NULL,
    detected_at_utc  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

IF OBJECT_ID('dq.LoadAudit', 'U') IS NOT NULL DROP TABLE dq.LoadAudit;
CREATE TABLE dq.LoadAudit (
    audit_id              BIGINT IDENTITY(1,1) PRIMARY KEY,
    run_timestamp_utc     DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
    dataset_name          NVARCHAR(100) NOT NULL,
    raw_rows              INT           NOT NULL,
    clean_rows            INT           NOT NULL,
    flagged_clean_rows    INT           NOT NULL,
    rejected_rows         INT           NOT NULL,
    warehouse_rows        INT           NOT NULL,
    reconciliation_status NVARCHAR(50)  NOT NULL,
    notes                 NVARCHAR(500) NULL
);
GO

/* ----------------------------------------------------------------------------
   Dimensional Warehouse Tables (dbo schema)
   ---------------------------------------------------------------------------- */
CREATE TABLE dbo.DimPatient (
    PatientKey         INT IDENTITY(1,1) PRIMARY KEY,
    patient_id         NVARCHAR(50)  NOT NULL UNIQUE,
    age                INT           NULL,
    age_group          NVARCHAR(20)  NOT NULL,
    gender             NVARCHAR(20)  NOT NULL,
    blood_type         NVARCHAR(10)  NULL,
    city               NVARCHAR(100) NULL,
    registration_date  DATE          NOT NULL,
    dq_flag            BIT           NOT NULL DEFAULT 0,
    dq_issue_summary   NVARCHAR(250) NULL,
    etl_loaded_at_utc  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.DimDevice (
    DeviceKey          INT IDENTITY(1,1) PRIMARY KEY,
    device_id          NVARCHAR(50)  NOT NULL UNIQUE,
    device_type        NVARCHAR(50)  NOT NULL,
    manufacturer       NVARCHAR(100) NULL,
    model              NVARCHAR(100) NULL,
    firmware_version   NVARCHAR(50)  NULL,
    purchase_date      DATE          NULL,
    dq_flag            BIT           NOT NULL DEFAULT 0,
    dq_issue_summary   NVARCHAR(250) NULL,
    etl_loaded_at_utc  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.DimWard (
    WardKey            INT IDENTITY(1,1) PRIMARY KEY,
    ward_id            NVARCHAR(50)  NOT NULL UNIQUE,
    ward_name          NVARCHAR(100) NOT NULL,
    department         NVARCHAR(100) NOT NULL,
    floor_number       INT           NOT NULL,
    bed_capacity       INT           NOT NULL,
    dq_flag            BIT           NOT NULL DEFAULT 0,
    dq_issue_summary   NVARCHAR(250) NULL,
    etl_loaded_at_utc  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.DimDateTime (
    DateTimeKey        INT           NOT NULL PRIMARY KEY,
    full_datetime_utc  DATETIME2(0)  NOT NULL,
    full_date          DATE          NOT NULL,
    year_num           INT           NOT NULL,
    month_num          INT           NOT NULL,
    month_name         NVARCHAR(20)  NOT NULL,
    day_num            INT           NOT NULL,
    hour_num           INT           NOT NULL,
    day_of_week_num    INT           NOT NULL,
    day_name           NVARCHAR(20)  NOT NULL,
    is_weekend         BIT           NOT NULL,
    time_bucket        NVARCHAR(20)  NOT NULL
);

CREATE TABLE dbo.DimAssignment (
    AssignmentKey      INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id      NVARCHAR(50)   NOT NULL UNIQUE,
    PatientKey         INT            NOT NULL REFERENCES dbo.DimPatient(PatientKey),
    DeviceKey          INT            NOT NULL REFERENCES dbo.DimDevice(DeviceKey),
    WardKey            INT            NOT NULL REFERENCES dbo.DimWard(WardKey),
    patient_id         NVARCHAR(50)   NOT NULL,
    device_id          NVARCHAR(50)   NOT NULL,
    ward_id            NVARCHAR(50)   NOT NULL,
    start_time_utc     DATETIME2(0)   NOT NULL,
    end_time_utc       DATETIME2(0)   NOT NULL,
    duration_hours     DECIMAL(10,2)  NOT NULL,
    etl_loaded_at_utc  DATETIME2(0)   NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.FactVitalReadings (
    VitalReadingKey       BIGINT IDENTITY(1,1) PRIMARY KEY,
    reading_id            NVARCHAR(50)  NOT NULL UNIQUE,
    PatientKey            INT           NOT NULL REFERENCES dbo.DimPatient(PatientKey),
    DeviceKey             INT           NOT NULL REFERENCES dbo.DimDevice(DeviceKey),
    WardKey               INT           NOT NULL REFERENCES dbo.DimWard(WardKey),
    AssignmentKey         INT           NOT NULL REFERENCES dbo.DimAssignment(AssignmentKey),
    DateTimeKey           INT           NOT NULL REFERENCES dbo.DimDateTime(DateTimeKey),
    reading_time_utc      DATETIME2(0)  NOT NULL,
    heart_rate_bpm        INT           NOT NULL,
    spo2_percent          INT           NOT NULL,
    temperature_c         DECIMAL(5,2)  NOT NULL,
    systolic_bp_mmhg      INT           NOT NULL,
    diastolic_bp_mmhg     INT           NOT NULL,
    respiratory_rate_bpm  INT           NOT NULL,
    ClinicalAlertFlag     BIT           NOT NULL,
    AlertReason           NVARCHAR(200) NULL,
    etl_loaded_at_utc     DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.FactDeviceStatusEvents (
    DeviceStatusEventKey  BIGINT IDENTITY(1,1) PRIMARY KEY,
    event_id              NVARCHAR(50)  NOT NULL UNIQUE,
    DeviceKey             INT           NOT NULL REFERENCES dbo.DimDevice(DeviceKey),
    AssignmentKey         INT           NULL REFERENCES dbo.DimAssignment(AssignmentKey),
    WardKey               INT           NULL REFERENCES dbo.DimWard(WardKey),
    DateTimeKey           INT           NOT NULL REFERENCES dbo.DimDateTime(DateTimeKey),
    event_time_utc        DATETIME2(0)  NOT NULL,
    event_type            NVARCHAR(50)  NOT NULL,
    device_status         NVARCHAR(50)  NOT NULL,
    battery_level_pct     INT           NOT NULL,
    signal_strength_dbm   INT           NOT NULL,
    sensor_status         NVARCHAR(50)  NOT NULL,
    error_code            NVARCHAR(100) NULL,
    IsOfflineOrError      BIT           NOT NULL,
    etl_loaded_at_utc     DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE INDEX IX_FactVitalReadings_PatientTime ON dbo.FactVitalReadings(PatientKey, reading_time_utc);
CREATE INDEX IX_FactVitalReadings_AssignmentTime ON dbo.FactVitalReadings(AssignmentKey, reading_time_utc);
CREATE INDEX IX_FactVitalReadings_DateTimeKey ON dbo.FactVitalReadings(DateTimeKey);
CREATE INDEX IX_FactDeviceStatusEvents_DeviceTime ON dbo.FactDeviceStatusEvents(DeviceKey, event_time_utc);
CREATE INDEX IX_FactDeviceStatusEvents_DateTimeKey ON dbo.FactDeviceStatusEvents(DateTimeKey);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dq.RejectedRecords') AND name = 'IX_RejectedRecords_Dataset')
    CREATE INDEX IX_RejectedRecords_Dataset ON dq.RejectedRecords(source_dataset);
GO
