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


