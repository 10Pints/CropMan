-- =============================================================================
-- CropMan — Domain 15: Worker Competency and Training
-- Tables:  CompetencyType, WorkerCompetencyRecord
-- Seed:    Bootstrap data for all reference / config tables
-- Schema:  dbo  |  Database: SQL Server  |  Auth: Windows
-- Version: added alongside schema v1.1
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SECTION 1 — NEW TABLES
-- -----------------------------------------------------------------------------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ---------------------------------------------------------------------------
-- CompetencyType  (DE26)
-- A defined category of operational skill or qualification.
-- R15.01.01 – R15.01.06
-- ---------------------------------------------------------------------------
CREATE TABLE [dbo].[CompetencyType] (
    [competency_type_id]    INT             IDENTITY(1,1)   NOT NULL,
    [competency_name]       NVARCHAR(200)   NOT NULL,
    [description]           NVARCHAR(1000)  NULL,
    -- Expiry policy
    [expiry_applies]        BIT             NOT NULL    CONSTRAINT [DF_CompetencyType_expiry_applies] DEFAULT (0),
    [renewal_period_days]   INT             NULL,   -- NULL when expiry_applies = 0
    -- Audit columns (standard 6)
    [created_by]            INT             NOT NULL,
    [created_at]            DATETIME        NOT NULL    CONSTRAINT [DF_CompetencyType_created_at]  DEFAULT (GETUTCDATE()),
    [updated_by]            INT             NOT NULL,
    [updated_at]            DATETIME        NOT NULL    CONSTRAINT [DF_CompetencyType_updated_at]  DEFAULT (GETUTCDATE()),
    [deleted_at]            DATETIME        NULL,
    [deleted_by]            INT             NULL,

    CONSTRAINT [PK_CompetencyType] PRIMARY KEY CLUSTERED ([competency_type_id] ASC),
    CONSTRAINT [UQ_CompetencyType_name] UNIQUE NONCLUSTERED ([competency_name] ASC),

    -- Renewal period must be positive when supplied
    CONSTRAINT [CK_CompetencyType_renewal_period]
        CHECK ([renewal_period_days] IS NULL OR [renewal_period_days] > 0),

    -- renewal_period_days is meaningless when expiry does not apply
    CONSTRAINT [CK_CompetencyType_expiry_consistency]
        CHECK ([expiry_applies] = 1 OR [renewal_period_days] IS NULL)
)
GO

-- ---------------------------------------------------------------------------
-- WorkerCompetencyRecord  (DE27)
-- Assessment outcome for a Farm Worker against a CompetencyType.
-- R15.02.01 – R15.02.06, R15.03.01 – R15.03.04
-- ---------------------------------------------------------------------------
CREATE TABLE [dbo].[WorkerCompetencyRecord] (
    [competency_record_id]  INT             IDENTITY(1,1)   NOT NULL,
    [farm_worker_id]        INT             NOT NULL,   -- FK → FarmWorker (table pending)
    [competency_type_id]    INT             NOT NULL,   -- FK → CompetencyType
    [assessment_date]       DATE            NOT NULL,
    -- Pass/fail only — no numeric score in Phase 1 (CD14)
    [result_code]           VARCHAR(10)     NOT NULL
        CONSTRAINT [CK_WorkerCompetencyRecord_result]
            CHECK ([result_code] IN ('Pass', 'Fail')),
    [certifying_officer_user_id] INT        NOT NULL,   -- FK → User; must hold Training Officer role (CD16)
    -- Expiry — NULL means permanent (inherits CompetencyType.expiry_applies = 0)
    [expiry_date]           DATE            NULL,
    [notes]                 NVARCHAR(1000)  NULL,
    -- Audit columns (standard 6)
    [created_by]            INT             NOT NULL,
    [created_at]            DATETIME        NOT NULL    CONSTRAINT [DF_WorkerCompetencyRecord_created_at]  DEFAULT (GETUTCDATE()),
    [updated_by]            INT             NOT NULL,
    [updated_at]            DATETIME        NOT NULL    CONSTRAINT [DF_WorkerCompetencyRecord_updated_at]  DEFAULT (GETUTCDATE()),
    [deleted_at]            DATETIME        NULL,
    [deleted_by]            INT             NULL,

    CONSTRAINT [PK_WorkerCompetencyRecord] PRIMARY KEY CLUSTERED ([competency_record_id] ASC)

    -- NOTE: Failed records are NEVER deleted (R15.02.05).
    -- Soft-delete (deleted_at) is present per standard pattern but application
    -- layer MUST NOT soft-delete fail records.  Enforce in stored procedure.
)
GO

-- Useful indexes for Job allocation competency check (R13.03.02a)
CREATE NONCLUSTERED INDEX [IX_WorkerCompetencyRecord_worker_type]
    ON [dbo].[WorkerCompetencyRecord] ([farm_worker_id] ASC, [competency_type_id] ASC)
    INCLUDE ([result_code], [expiry_date], [deleted_at])
GO

CREATE NONCLUSTERED INDEX [IX_WorkerCompetencyRecord_expiry]
    ON [dbo].[WorkerCompetencyRecord] ([expiry_date] ASC)
    WHERE [deleted_at] IS NULL AND [result_code] = 'Pass'
GO


-- -----------------------------------------------------------------------------
-- SECTION 2 — FOREIGN KEYS
-- Note: FarmWorker table has not yet been scripted.
-- FK_WorkerCompetencyRecord_FarmWorker is therefore deferred — add it when
-- the FarmWorker CREATE TABLE script is committed.
-- -----------------------------------------------------------------------------

ALTER TABLE [dbo].[WorkerCompetencyRecord]
    ADD CONSTRAINT [FK_WorkerCompetencyRecord_CompetencyType]
    FOREIGN KEY ([competency_type_id])
    REFERENCES [dbo].[CompetencyType] ([competency_type_id])
GO

ALTER TABLE [dbo].[WorkerCompetencyRecord]
    ADD CONSTRAINT [FK_WorkerCompetencyRecord_CertifyingOfficer]
    FOREIGN KEY ([certifying_officer_user_id])
    REFERENCES [dbo].[User] ([user_id])
GO

ALTER TABLE [dbo].[WorkerCompetencyRecord]
    ADD CONSTRAINT [FK_WorkerCompetencyRecord_CreatedBy]
    FOREIGN KEY ([created_by])
    REFERENCES [dbo].[User] ([user_id])
GO

ALTER TABLE [dbo].[WorkerCompetencyRecord]
    ADD CONSTRAINT [FK_WorkerCompetencyRecord_UpdatedBy]
    FOREIGN KEY ([updated_by])
    REFERENCES [dbo].[User] ([user_id])
GO

ALTER TABLE [dbo].[CompetencyType]
    ADD CONSTRAINT [FK_CompetencyType_CreatedBy]
    FOREIGN KEY ([created_by])
    REFERENCES [dbo].[User] ([user_id])
GO

ALTER TABLE [dbo].[CompetencyType]
    ADD CONSTRAINT [FK_CompetencyType_UpdatedBy]
    FOREIGN KEY ([updated_by])
    REFERENCES [dbo].[User] ([user_id])
GO


-- -----------------------------------------------------------------------------
-- SECTION 3 — SYSTEM CONFIG KEY (R15.03.03)
-- CompetencyExpiryAlertDays — number of days before expiry that alerts fire.
-- Insert into SystemConfig seed below or add individually if table already has rows.
-- -----------------------------------------------------------------------------
-- Covered in the seed block below.


-- =============================================================================
-- SECTION 4 — BOOTSTRAP SEED DATA
-- =============================================================================
-- Conventions:
--   • All seed rows use created_by = 1, updated_by = 1  (SystemAdmin user, id=1)
--   • Seed rows use GETUTCDATE() for timestamps
--   • Tables with manual PKs (no IDENTITY) receive explicit ID values
--   • IDENTITY tables use SET IDENTITY_INSERT where we need stable IDs;
--     otherwise we let SQL Server assign them and reference by natural key
--   • User table has no IDENTITY (manual ID per design decision)
-- =============================================================================


-- ---------------------------------------------------------------------------
-- 4.1  User — System bootstrap account
-- user_id = 1 is the "system" user used for seed-row audit columns.
-- ---------------------------------------------------------------------------
INSERT INTO [dbo].[User]
    ([user_id], [username], [email], [password_hash], [last_login_at], [data_quality_score])
VALUES
    (1, N'system', N'system@cropman.local', N'NOT_A_REAL_HASH', NULL, NULL)
GO

-- ---------------------------------------------------------------------------
-- 4.2  Language
-- ---------------------------------------------------------------------------
INSERT INTO [dbo].[Language] ([id], [name], [created_at], [updated_at], [created_by], [updated_by])
VALUES
    (1, N'English',   GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2, N'Filipino',  GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3, N'Cebuano',   GETUTCDATE(), GETUTCDATE(), 1, 1)
GO

-- ---------------------------------------------------------------------------
-- 4.3  Role  (R11.02 — defined roles)
-- ---------------------------------------------------------------------------
SET IDENTITY_INSERT [dbo].[Role] ON
GO
INSERT INTO [dbo].[Role]
    ([role_id], [role_name], [created_at], [updated_at], [created_by], [updated_by])
VALUES
    (1, 'SystemAdministrator', GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2, 'FarmOwner',           GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3, 'Dispatcher',          GETUTCDATE(), GETUTCDATE(), 1, 1),
    (4, 'FieldMonitor',        GETUTCDATE(), GETUTCDATE(), 1, 1),
    (5, 'Agronomist',          GETUTCDATE(), GETUTCDATE(), 1, 1),
    (6, 'BlueprintModerator',  GETUTCDATE(), GETUTCDATE(), 1, 1),
    (7, 'FinanceViewer',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    (8, 'ReadOnly',            GETUTCDATE(), GETUTCDATE(), 1, 1),
    (9, 'TrainingOfficer',     GETUTCDATE(), GETUTCDATE(), 1, 1)   -- R11.02 addition in v1.1
GO
SET IDENTITY_INSERT [dbo].[Role] OFF
GO

-- ---------------------------------------------------------------------------
-- 4.4  SoilType  (reference — manual IDs per design)
-- ---------------------------------------------------------------------------
INSERT INTO [dbo].[SoilType]
    ([soil_type_code], [description_key], [created_at], [updated_at], [created_by], [updated_by])
VALUES
    ('SandyLoam',    'soiltype.sandyloam.desc',    GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('ClayLoam',     'soiltype.clayloam.desc',     GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('LateraticClay','soiltype.lateraticclay.desc',GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('Loam',         'soiltype.loam.desc',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('SiltLoam',     'soiltype.siltloam.desc',     GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('Sandy',        'soiltype.sandy.desc',        GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('Clay',         'soiltype.clay.desc',         GETUTCDATE(), GETUTCDATE(), 1, 1)
GO

-- ---------------------------------------------------------------------------
-- 4.5  State — all state-machined objects
-- (Plot, CropPlan, Blueprint, Job)
-- ---------------------------------------------------------------------------
SET IDENTITY_INSERT [dbo].[State] ON
GO
INSERT INTO [dbo].[State]
    ([state_id], [object_type_code], [state_code], [state_name_key], [is_terminal],
     [created_at], [updated_at], [created_by], [updated_by])
VALUES
-- Plot states
    (1,  'Plot', 'Unallocated',  'state.plot.unallocated',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2,  'Plot', 'Allocated',    'state.plot.allocated',    0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3,  'Plot', 'Growing',      'state.plot.growing',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (4,  'Plot', 'Harvested',    'state.plot.harvested',    0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (5,  'Plot', 'Fallow',       'state.plot.fallow',       0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (6,  'Plot', 'Rehabilitating','state.plot.rehabilitating',0,GETUTCDATE(), GETUTCDATE(), 1, 1),
-- CropPlan states
    (10, 'CropPlan', 'Draft',       'state.cropplan.draft',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (11, 'CropPlan', 'Active',      'state.cropplan.active',     0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (12, 'CropPlan', 'Completed',   'state.cropplan.completed',  1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (13, 'CropPlan', 'Cancelled',   'state.cropplan.cancelled',  1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (14, 'CropPlan', 'Suspended',   'state.cropplan.suspended',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
-- Blueprint states
    (20, 'Blueprint', 'Draft',      'state.blueprint.draft',     0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (21, 'Blueprint', 'UnderReview','state.blueprint.underreview',0,GETUTCDATE(), GETUTCDATE(), 1, 1),
    (22, 'Blueprint', 'Active',     'state.blueprint.active',    0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (23, 'Blueprint', 'Superseded', 'state.blueprint.superseded',1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (24, 'Blueprint', 'Retired',    'state.blueprint.retired',   1, GETUTCDATE(), GETUTCDATE(), 1, 1),
-- Job states
    (30, 'Job', 'Generated',    'state.job.generated',   0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (31, 'Job', 'Assigned',     'state.job.assigned',    0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (32, 'Job', 'Acknowledged', 'state.job.acknowledged',0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (33, 'Job', 'InProgress',   'state.job.inprogress',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (34, 'Job', 'Completed',    'state.job.completed',   0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (35, 'Job', 'Verified',     'state.job.verified',    1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (36, 'Job', 'Rejected',     'state.job.rejected',    0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (37, 'Job', 'Cancelled',    'state.job.cancelled',   1, GETUTCDATE(), GETUTCDATE(), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[State] OFF
GO

-- ---------------------------------------------------------------------------
-- 4.6  StateTransition — valid transitions
-- ---------------------------------------------------------------------------
SET IDENTITY_INSERT [dbo].[StateTransition] ON
GO
INSERT INTO [dbo].[StateTransition]
    ([state_transition_id], [object_type_code], [from_state_id], [to_state_id],
     [required_role_id], [operation_name], [can_be_automated],
     [created_at], [updated_at], [created_by], [updated_by])
VALUES
-- Plot
    (1,  'Plot', 1, 2,  3,    'Allocate Plot',          0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2,  'Plot', 2, 3,  3,    'Mark Growing',           0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3,  'Plot', 3, 4,  3,    'Mark Harvested',         0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (4,  'Plot', 4, 1,  3,    'Return to Unallocated',  1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (5,  'Plot', 4, 5,  2,    'Set Fallow',             0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (6,  'Plot', 5, 1,  2,    'End Fallow',             0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (7,  'Plot', 1, 6,  2,    'Begin Rehabilitation',   0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (8,  'Plot', 6, 1,  2,    'Complete Rehabilitation',0, GETUTCDATE(), GETUTCDATE(), 1, 1),
-- CropPlan
    (10, 'CropPlan', 10, 11,  2,    'Activate Plan',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (11, 'CropPlan', 11, 12,  2,    'Complete Plan',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (12, 'CropPlan', 10, 13,  2,    'Cancel Draft Plan',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (13, 'CropPlan', 11, 13,  2,    'Cancel Active Plan', 0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (14, 'CropPlan', 11, 14,  2,    'Suspend Plan',       0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (15, 'CropPlan', 14, 11,  2,    'Resume Plan',        0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (16, 'CropPlan', 10, 11,  1,    'Admin Activate',     0, GETUTCDATE(), GETUTCDATE(), 1, 1),
-- Blueprint
    (20, 'Blueprint', 20, 21, 5,    'Submit for Review',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (21, 'Blueprint', 21, 22, 6,    'Approve Blueprint',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (22, 'Blueprint', 21, 20, 6,    'Return for Revision',0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (23, 'Blueprint', 22, 23, 1,    'Supersede Blueprint',0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (24, 'Blueprint', 22, 24, 1,    'Retire Blueprint',   0, GETUTCDATE(), GETUTCDATE(), 1, 1),
-- Job
    (30, 'Job', 30, 31,  3,    'Assign Job',            0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (31, 'Job', 31, 32,  NULL, 'Acknowledge Job',        0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (32, 'Job', 32, 33,  NULL, 'Start Job',              0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (33, 'Job', 33, 34,  NULL, 'Complete Job',           0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (34, 'Job', 34, 35,  3,    'Verify Completion',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (35, 'Job', 34, 36,  3,    'Reject Completion',      0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (36, 'Job', 36, 31,  3,    'Reassign Rejected Job',  0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (37, 'Job', 30, 37,  3,    'Cancel Generated Job',   0, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (38, 'Job', 31, 37,  3,    'Cancel Assigned Job',    0, GETUTCDATE(), GETUTCDATE(), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[StateTransition] OFF
GO

-- ---------------------------------------------------------------------------
-- 4.7  SystemConfig  (R14 + R15.03.03)
-- ---------------------------------------------------------------------------
SET IDENTITY_INSERT [dbo].[SystemConfig] ON
GO
INSERT INTO [dbo].[SystemConfig]
    ([config_id], [config_key], [config_value], [description_key], [last_updated_by],
     [created_at], [updated_at], [created_by], [updated_by])
VALUES
    (1, 'JobGenerationLeadDays',           '7',   'config.job_generation_lead_days.desc',          1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2, 'IrrigationDeficitThresholdMm',    '20',  'config.irrigation_deficit_threshold_mm.desc',   1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3, 'DefaultRainfallEffectivenessPct', '80',  'config.default_rainfall_effectiveness_pct.desc',1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (4, 'QualityGradeScale',               '1-5', 'config.quality_grade_scale.desc',               1, GETUTCDATE(), GETUTCDATE(), 1, 1),
    (5, 'CompetencyExpiryAlertDays',       '30',  'config.competency_expiry_alert_days.desc',       1, GETUTCDATE(), GETUTCDATE(), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[SystemConfig] OFF
GO

-- ---------------------------------------------------------------------------
-- 4.8  CompetencyType — Phase 1 required types  (R15.01.05)
-- ---------------------------------------------------------------------------
SET IDENTITY_INSERT [dbo].[CompetencyType] ON
GO
INSERT INTO [dbo].[CompetencyType]
    ([competency_type_id], [competency_name], [description],
     [expiry_applies], [renewal_period_days],
     [created_at], [updated_at], [created_by], [updated_by])
VALUES
    (1, 'Chemical Spraying',
        'Authorisation to prepare and apply registered agrochemicals. Covers PPE use, mixing, application rates, and PHI compliance.',
        1, 365,       -- annual renewal
        GETUTCDATE(), GETUTCDATE(), 1, 1),
    (2, 'Tractor Operation',
        'Competency to operate a walk-behind or ride-on tractor with implements (rotary tiller, subsoiler, ridger).',
        1, 730,       -- biennial renewal
        GETUTCDATE(), GETUTCDATE(), 1, 1),
    (3, 'Harvest Handling',
        'Safe and quality-compliant harvesting procedures including grading, post-harvest handling, and cold chain requirements.',
        0, NULL,      -- permanent once achieved
        GETUTCDATE(), GETUTCDATE(), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[CompetencyType] OFF
GO

-- ---------------------------------------------------------------------------
-- 4.9  LocalisedText — seed keys for English only
-- (Remaining languages to be added in a follow-on translation pass)
-- ---------------------------------------------------------------------------
INSERT INTO [dbo].[LocalisedText]
    ([concept_key], [language_code], [text_value],
     [created_at], [updated_at], [created_by], [updated_by])
VALUES
-- Soil types
    ('soiltype.sandyloam.desc',     'en', 'Sandy Loam — well-draining, moderate water retention',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.clayloam.desc',      'en', 'Clay Loam — moderate drainage, good nutrient retention',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.lateraticclay.desc', 'en', 'Lateritic Clay — iron-rich, compaction-prone, low fertility',  GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.loam.desc',          'en', 'Loam — balanced texture, ideal general agriculture',           GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.siltloam.desc',      'en', 'Silt Loam — fine-textured, good moisture retention',           GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.sandy.desc',         'en', 'Sandy — fast-draining, low nutrient retention',                GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('soiltype.clay.desc',          'en', 'Clay — slow drainage, high shrink-swell, compaction risk',     GETUTCDATE(), GETUTCDATE(), 1, 1),
-- State names
    ('state.plot.unallocated',      'en', 'Unallocated',    GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.plot.allocated',        'en', 'Allocated',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.plot.growing',          'en', 'Growing',        GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.plot.harvested',        'en', 'Harvested',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.plot.fallow',           'en', 'Fallow',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.plot.rehabilitating',   'en', 'Rehabilitating', GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.cropplan.draft',        'en', 'Draft',          GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.cropplan.active',       'en', 'Active',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.cropplan.completed',    'en', 'Completed',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.cropplan.cancelled',    'en', 'Cancelled',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.cropplan.suspended',    'en', 'Suspended',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.blueprint.draft',       'en', 'Draft',          GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.blueprint.underreview', 'en', 'Under Review',   GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.blueprint.active',      'en', 'Active',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.blueprint.superseded',  'en', 'Superseded',     GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.blueprint.retired',     'en', 'Retired',        GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.generated',         'en', 'Generated',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.assigned',          'en', 'Assigned',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.acknowledged',      'en', 'Acknowledged',   GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.inprogress',        'en', 'In Progress',    GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.completed',         'en', 'Completed',      GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.verified',          'en', 'Verified',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.rejected',          'en', 'Rejected',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('state.job.cancelled',         'en', 'Cancelled',      GETUTCDATE(), GETUTCDATE(), 1, 1),
-- SystemConfig descriptions
    ('config.job_generation_lead_days.desc',           'en', 'Days in advance to generate Jobs from Blueprint schedule',       GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('config.irrigation_deficit_threshold_mm.desc',    'en', 'Deficit in mm above which an irrigation Job is auto-generated', GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('config.default_rainfall_effectiveness_pct.desc', 'en', 'Default percentage of gross rainfall counted as effective',     GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('config.quality_grade_scale.desc',                'en', 'Harvest quality grade scale (1 = premium, 5 = reject)',         GETUTCDATE(), GETUTCDATE(), 1, 1),
    ('config.competency_expiry_alert_days.desc',       'en', 'Days before competency expiry to send renewal alert',           GETUTCDATE(), GETUTCDATE(), 1, 1)
GO


-- =============================================================================
-- SECTION 5 — KNOWN ISSUES TO ACTION
-- =============================================================================
-- These are noted here for visibility — NOT fixed in this script.
--
-- 1. RoleAction still has [creation] INT NOT NULL (Bug #2 was fixed on other
--    tables but RoleAction was missed — still shows in current SQL file).
--    FIX: ALTER TABLE [dbo].[RoleAction] DROP COLUMN [creation];
--
-- 2. AgrochemicalIngredient still has [creation] INT NOT NULL (same issue).
--    FIX: ALTER TABLE [dbo].[AgrochemicalIngredient] DROP COLUMN [creation];
--
-- 3. Audit column naming inconsistency: the SQL file uses updated_by/updated_at
--    but the ER model document specifies modified_by/modified_at.
--    The SQL file is the source of truth; ER model should be updated to match.
--    No data impact — purely a documentation alignment.
--
-- 4. FK_WorkerCompetencyRecord_FarmWorker is intentionally omitted here
--    because the FarmWorker table has not yet been scripted.
--    Add this FK when the FarmWorker table is committed:
--
--    ALTER TABLE [dbo].[WorkerCompetencyRecord]
--        ADD CONSTRAINT [FK_WorkerCompetencyRecord_FarmWorker]
--        FOREIGN KEY ([farm_worker_id])
--        REFERENCES [dbo].[FarmWorker] ([farm_worker_id]);
--
-- 5. The BlueprintActivity table (not yet scripted) will need a
--    required_competency_type_id INT NULL FK → CompetencyType column
--    to support R15.01.06 (Job type to CompetencyType mapping).
-- =============================================================================
