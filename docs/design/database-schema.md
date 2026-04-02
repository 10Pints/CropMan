# CropMan — Database Schema
**Version:** 0.1  
**Date:** 2026-04-01  
**Author:** Terry (Project Owner)  
**Status:** Draft  
**Repository:** CropMan  
**Document Path:** /docs/design/database-schema.md  

---

## Document Control

| Version | Date | Author | Changes |
|---|---|---|---|
| 0.1 | 2026-04-01 | Terry | Initial schema derived from ER Model v0.1 and Requirements Specification v1.0 |

---

## 1. Design Decisions

| Ref | Decision |
|---|---|
| DD01 | AuditLog: single table, JSON detail column, persisted computed columns (record_id, table_name) |
| DD02 | Multilingual: single LocalisedText table (concept_key, language_code, text) |
| DD03 | Soft delete: deleted_at DATETIME NULL on all entity tables |
| DD04 | State machine: externalised — State, StateTransition, StateTransitionLog |
| DD05 | Primary keys: surrogate INT IDENTITY on all tables |
| DD06 | Standard audit columns on all tables: created_by, created_at, modified_by, modified_at |
| DD07 | Single CropMan database, six schemas: core / know / ref / cfg / audit / water |
| DD08 | Authentication: Windows authentication only for API service account |
| DD09 | Currency: Philippine Peso stored as DECIMAL(14,2) |

---

## 2. Database and Schema Setup

```sql
-- ============================================================
-- DATABASE CREATION
-- ============================================================
CREATE DATABASE CropMan
    COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

USE CropMan;
GO
/*
-- ============================================================
-- SCHEMAS
-- ============================================================
 CREATE SCHEMA core;   -- Operational tables: Farm, Field, Plot, -- CropPlan, Job
 GO
CREATE SCHEMA know;   -- Knowledge base: Blueprint, Agrochemical, Crop
GO
CREATE SCHEMA ref;    -- Reference data: State, Role, Action, SoilType
GO
CREATE SCHEMA cfg;    -- Configuration: SystemConfig, LocalisedText
GO
CREATE SCHEMA audit;  -- Audit log, state transition log
GO
CREATE SCHEMA water;  -- Water management
GO
```
*/

---

-- ## 3. Standard Column Macro
-- 
-- The following columns appear on every entity table. They are shown here once and referenced as **[STANDARD AUDIT COLUMNS]** in individual table definitions.
-- 
-- ```sql
-- [STANDARD AUDIT COLUMNS]
-- created_by      INT          NOT NULL,   -- FK → ref.User.user_id
-- created_at      DATETIME     NOT NULL DEFAULT GETUTCDATE(),
-- modified_by     INT          NOT NULL,   -- FK → ref.User.user_id
-- modified_at     DATETIME     NOT NULL DEFAULT GETUTCDATE(),
-- deleted_at      DATETIME     NULL        -- NULL = active record
-- ```

---

-- ## 4. Schema: ref — Reference and Configuration
-- 
-- Reference tables are created first as they are referenced by FKs across all other schemas.
-- 
-- ```sql
-- ============================================================
-- ref.User
-- System user accounts
-- ============================================================
CREATE TABLE dbo.[User] (
    user_id                 INT             NOT NULL IDENTITY(1,1),
    username                NVARCHAR(100)   NOT NULL,
    email                   NVARCHAR(200)   NOT NULL,
    password_hash           NVARCHAR(500)   NOT NULL,
    preferred_language_code CHAR(10)        NOT NULL CONSTRAINT DF_User_lang DEFAULT 'en',
    last_login_at           DATETIME        NULL,
    data_quality_score      DECIMAL(5,2)    NULL,
    is_blueprint_moderator  BIT             NOT NULL CONSTRAINT DF_User_mod DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by              INT             NOT NULL,
    created_at              DATETIME        NOT NULL CONSTRAINT DF_User_cat DEFAULT GETUTCDATE(),
    modified_by             INT             NOT NULL,
    modified_at             DATETIME        NOT NULL CONSTRAINT DF_User_mat DEFAULT GETUTCDATE(),
    deleted_at              DATETIME        NULL,

    CONSTRAINT PK_User PRIMARY KEY (user_id),
    CONSTRAINT UQ_User_username UNIQUE (username),
    CONSTRAINT UQ_User_email UNIQUE (email)
);
GO

-- ============================================================
-- ref.Role
-- System roles (SystemAdministrator, Harvester, etc.)
-- ============================================================
CREATE TABLE dbo.Role (
    role_id         INT             NOT NULL IDENTITY(1,1),
    role_code       VARCHAR(50)     NOT NULL,
    role_name_key   VARCHAR(100)    NOT NULL,   -- FK → cfg.LocalisedText.concept_key
    -- [STANDARD AUDIT COLUMNS]
    created_by      INT             NOT NULL,
    created_at      DATETIME        NOT NULL CONSTRAINT DF_Role_cat DEFAULT GETUTCDATE(),
    modified_by     INT             NOT NULL,
    modified_at     DATETIME        NOT NULL CONSTRAINT DF_Role_mat DEFAULT GETUTCDATE(),
    deleted_at      DATETIME        NULL,

    CONSTRAINT PK_Role PRIMARY KEY (role_id),
    CONSTRAINT UQ_Role_code UNIQUE (role_code)
);
GO

-- ============================================================
-- ref.Action
-- All system actions that can be permission-controlled
-- ============================================================
CREATE TABLE dbo.Action (
    action_id       INT             NOT NULL IDENTITY(1,1),
    action_code     VARCHAR(100)    NOT NULL,   -- e.g. 'CropPlan.Create'
    action_name_key VARCHAR(100)    NOT NULL,
    description_key VARCHAR(100)    NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by      INT             NOT NULL,
    created_at      DATETIME        NOT NULL CONSTRAINT DF_Action_cat DEFAULT GETUTCDATE(),
    modified_by     INT             NOT NULL,
    modified_at     DATETIME        NOT NULL CONSTRAINT DF_Action_mat DEFAULT GETUTCDATE(),
    deleted_at      DATETIME        NULL,

    CONSTRAINT PK_Action PRIMARY KEY (action_id),
    CONSTRAINT UQ_Action_code UNIQUE (action_code)
);
GO

-- ============================================================
-- ref.RoleAction
-- Junction: which Actions are permitted for each Role
-- ============================================================
CREATE TABLE dbo.RoleAction (
    role_action_id  INT     NOT NULL IDENTITY(1,1),
    role_id         INT     NOT NULL,
    action_id       INT     NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by      INT     NOT NULL,
    created_at      DATETIME NOT NULL CONSTRAINT DF_RoleAction_cat DEFAULT GETUTCDATE(),
    modified_by     INT     NOT NULL,
    modified_at     DATETIME NOT NULL CONSTRAINT DF_RoleAction_mat DEFAULT GETUTCDATE(),
    deleted_at      DATETIME NULL,

    CONSTRAINT PK_RoleAction PRIMARY KEY (role_action_id),
    CONSTRAINT UQ_RoleAction UNIQUE (role_id, action_id),
    CONSTRAINT FK_RoleAction_Role FOREIGN KEY (role_id) REFERENCES ref.Role(role_id),
    CONSTRAINT FK_RoleAction_Action FOREIGN KEY (action_id) REFERENCES ref.Action(action_id)
);
GO

-- ============================================================
-- ref.UserRole
-- Junction: User to Role assignments
-- ============================================================
CREATE TABLE dbo.UserRole (
    user_role_id    INT         NOT NULL IDENTITY(1,1),
    user_id         INT         NOT NULL,
    role_id         INT         NOT NULL,
    assigned_at     DATETIME    NOT NULL,
    assigned_by     INT         NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by      INT         NOT NULL,
    created_at      DATETIME    NOT NULL CONSTRAINT DF_UserRole_cat DEFAULT GETUTCDATE(),
    modified_by     INT         NOT NULL,
    modified_at     DATETIME    NOT NULL CONSTRAINT DF_UserRole_mat DEFAULT GETUTCDATE(),
    deleted_at      DATETIME    NULL,

    CONSTRAINT PK_UserRole PRIMARY KEY (user_role_id),
    CONSTRAINT UQ_UserRole UNIQUE (user_id, role_id),
    CONSTRAINT FK_UserRole_User FOREIGN KEY (user_id) REFERENCES ref.[User](user_id),
    CONSTRAINT FK_UserRole_Role FOREIGN KEY (role_id) REFERENCES ref.Role(role_id),
    CONSTRAINT FK_UserRole_AssignedBy FOREIGN KEY (assigned_by) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- ref.State
-- All valid states for all state-machined objects
-- ============================================================
CREATE TABLE dbo.State (
    state_id            INT             NOT NULL IDENTITY(1,1),
    object_type_code    VARCHAR(30)     NOT NULL,   -- Plot / CropPlan / Blueprint / Job
    state_code          VARCHAR(30)     NOT NULL,
    state_name_key      VARCHAR(100)    NOT NULL,
    is_terminal         BIT             NOT NULL CONSTRAINT DF_State_terminal DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by          INT             NOT NULL,
    created_at          DATETIME        NOT NULL CONSTRAINT DF_State_cat DEFAULT GETUTCDATE(),
    modified_by         INT             NOT NULL,
    modified_at         DATETIME        NOT NULL CONSTRAINT DF_State_mat DEFAULT GETUTCDATE(),
    deleted_at          DATETIME        NULL,

    CONSTRAINT PK_State PRIMARY KEY (state_id),
    CONSTRAINT UQ_State UNIQUE (object_type_code, state_code)
);
GO

-- ============================================================
-- ref.StateTransition
-- Valid transitions between states with required role
-- ============================================================
CREATE TABLE dbo.StateTransition (
    state_transition_id INT             NOT NULL IDENTITY(1,1),
    object_type_code    VARCHAR(30)     NOT NULL,
    from_state_id       INT             NOT NULL,
    to_state_id         INT             NOT NULL,
    required_role_id    INT             NULL,       -- NULL = any authenticated user
    operation_name      VARCHAR(100)    NOT NULL,
    can_be_automated    BIT             NOT NULL CONSTRAINT DF_ST_auto DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by          INT             NOT NULL,
    created_at          DATETIME        NOT NULL CONSTRAINT DF_ST_cat DEFAULT GETUTCDATE(),
    modified_by         INT             NOT NULL,
    modified_at         DATETIME        NOT NULL CONSTRAINT DF_ST_mat DEFAULT GETUTCDATE(),
    deleted_at          DATETIME        NULL,

    CONSTRAINT PK_StateTransition PRIMARY KEY (state_transition_id),
    CONSTRAINT FK_ST_FromState FOREIGN KEY (from_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT FK_ST_ToState FOREIGN KEY (to_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT FK_ST_Role FOREIGN KEY (required_role_id) REFERENCES ref.Role(role_id)
);
GO

-- ============================================================
-- ref.SoilType
-- Reference list of standard soil classifications
-- ============================================================
CREATE TABLE dbo.SoilType (
    soil_type_id        INT             NOT NULL IDENTITY(1,1),
    soil_type_code      VARCHAR(30)     NOT NULL,
    description_key     VARCHAR(100)    NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by          INT             NOT NULL,
    created_at          DATETIME        NOT NULL CONSTRAINT DF_SoilType_cat DEFAULT GETUTCDATE(),
    modified_by         INT             NOT NULL,
    modified_at         DATETIME        NOT NULL CONSTRAINT DF_SoilType_mat DEFAULT GETUTCDATE(),
    deleted_at          DATETIME        NULL,

    CONSTRAINT PK_SoilType PRIMARY KEY (soil_type_id),
    CONSTRAINT UQ_SoilType_code UNIQUE (soil_type_code)
);
GO
```

---

## 5. Schema: cfg — Configuration

```sql
-- ============================================================
-- cfg.LocalisedText
-- All user-facing text keyed by concept and language
-- ============================================================
CREATE TABLE dbo.LocalisedText (
    localised_text_id   INT             NOT NULL IDENTITY(1,1),
    concept_key         VARCHAR(100)    NOT NULL,
    language_code       CHAR(10)        NOT NULL,
    text_value          NVARCHAR(1000)  NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by          INT             NOT NULL,
    created_at          DATETIME        NOT NULL CONSTRAINT DF_LT_cat DEFAULT GETUTCDATE(),
    modified_by         INT             NOT NULL,
    modified_at         DATETIME        NOT NULL CONSTRAINT DF_LT_mat DEFAULT GETUTCDATE(),
    deleted_at          DATETIME        NULL,

    CONSTRAINT PK_LocalisedText PRIMARY KEY (localised_text_id),
    CONSTRAINT UQ_LocalisedText UNIQUE (concept_key, language_code)
);
GO

CREATE INDEX IX_LocalisedText_concept ON cfg.LocalisedText (concept_key);
GO

-- ============================================================
-- cfg.SystemConfig
-- Key-value store for configurable system parameters
-- ============================================================
CREATE TABLE dbo.SystemConfig (
    config_id           INT             NOT NULL IDENTITY(1,1),
    config_key          VARCHAR(100)    NOT NULL,
    config_value        NVARCHAR(500)   NOT NULL,
    description_key     VARCHAR(100)    NULL,
    last_updated_by     INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by          INT             NOT NULL,
    created_at          DATETIME        NOT NULL CONSTRAINT DF_SC_cat DEFAULT GETUTCDATE(),
    modified_by         INT             NOT NULL,
    modified_at         DATETIME        NOT NULL CONSTRAINT DF_SC_mat DEFAULT GETUTCDATE(),
    deleted_at          DATETIME        NULL,

    CONSTRAINT PK_SystemConfig PRIMARY KEY (config_id),
    CONSTRAINT UQ_SystemConfig_key UNIQUE (config_key),
    CONSTRAINT FK_SystemConfig_User FOREIGN KEY (last_updated_by) REFERENCES ref.[User](user_id)
);
GO

-- Seed data: Phase 1 configuration defaults
INSERT INTO cfg.SystemConfig (config_key, config_value, last_updated_by, created_by, modified_by)
VALUES
    ('JobGenerationLeadDays',           '7',    1, 1, 1),
    ('IrrigationDeficitThresholdMm',    '20',   1, 1, 1),
    ('DefaultRainfallEffectivenessPct', '80',   1, 1, 1),
    ('QualityGradeScale',               '1-5',  1, 1, 1),
    ('QualityGrade1Label',              'Premium',  1, 1, 1),
    ('QualityGrade5Label',              'Reject',   1, 1, 1);
GO
```

---

## 6. Schema: audit — Audit and State Transition Logs

```sql
-- ============================================================
-- audit.AuditLog
-- Immutable record of all data-modifying actions.
-- INSERT ONLY. No UPDATE or DELETE permitted.
-- ============================================================
CREATE TABLE dbo.AuditLog (
    audit_log_id        BIGINT          NOT NULL IDENTITY(1,1),
    user_id             INT             NOT NULL,
    role_ids            NVARCHAR(200)   NOT NULL,   -- JSON array of role_ids at time of action
    action_code         VARCHAR(100)    NOT NULL,   -- e.g. 'CropPlan.Cancel'
    action_timestamp    DATETIME        NOT NULL CONSTRAINT DF_AL_ts DEFAULT GETUTCDATE(),
    detail              NVARCHAR(MAX)   NOT NULL,   -- JSON payload, action-specific

    -- Persisted computed columns for indexed lookups
    record_id           AS CONVERT(INT, JSON_VALUE(detail, '$.record_id')) PERSISTED,
    table_name          AS JSON_VALUE(detail, '$.table_name') PERSISTED,

    CONSTRAINT PK_AuditLog PRIMARY KEY (audit_log_id)
);
GO

-- Indexes on computed columns to support common queries
CREATE INDEX IX_AuditLog_record    ON audit.AuditLog (table_name, record_id);
CREATE INDEX IX_AuditLog_user      ON audit.AuditLog (user_id, action_timestamp);
CREATE INDEX IX_AuditLog_action    ON audit.AuditLog (action_code, action_timestamp);
GO

-- ============================================================
-- audit.StateTransitionLog
-- Immutable record of every object state change.
-- INSERT ONLY.
-- ============================================================
CREATE TABLE dbo.StateTransitionLog (
    state_transition_log_id BIGINT      NOT NULL IDENTITY(1,1),
    object_type_code        VARCHAR(30) NOT NULL,
    record_id               INT         NOT NULL,
    state_transition_id     INT         NOT NULL,
    from_state_id           INT         NOT NULL,
    to_state_id             INT         NOT NULL,
    triggered_by_user_id    INT         NULL,       -- NULL if automated
    triggered_at            DATETIME    NOT NULL CONSTRAINT DF_STL_ts DEFAULT GETUTCDATE(),
    trigger_source_code     VARCHAR(20) NOT NULL,   -- Manual / System / JobCompletion
    notes                   NVARCHAR(500) NULL,

    CONSTRAINT PK_StateTransitionLog PRIMARY KEY (state_transition_log_id),
    CONSTRAINT FK_STL_Transition FOREIGN KEY (state_transition_id)
        REFERENCES ref.StateTransition(state_transition_id),
    CONSTRAINT FK_STL_FromState FOREIGN KEY (from_state_id)
        REFERENCES ref.State(state_id),
    CONSTRAINT FK_STL_ToState FOREIGN KEY (to_state_id)
        REFERENCES ref.State(state_id)
);
GO

CREATE INDEX IX_STL_object ON audit.StateTransitionLog (object_type_code, record_id);
GO
```

---

## 7. Schema: core — Organisation and Land

```sql
-- ============================================================
-- core.Farmer
-- ============================================================
CREATE TABLE dbo.Farmer (
    farmer_id               INT             NOT NULL IDENTITY(1,1),
    user_id                 INT             NOT NULL,
    full_name               NVARCHAR(200)   NOT NULL,
    contact_phone           NVARCHAR(50)    NULL,
    contact_email           NVARCHAR(200)   NULL,
    preferred_language_code CHAR(10)        NOT NULL CONSTRAINT DF_Farmer_lang DEFAULT 'en',
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Farmer_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Farmer_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Farmer PRIMARY KEY (farmer_id),
    CONSTRAINT UQ_Farmer_user UNIQUE (user_id),
    CONSTRAINT FK_Farmer_User FOREIGN KEY (user_id) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.Farm
-- ============================================================
CREATE TABLE dbo.Farm (
    farm_id             INT             NOT NULL IDENTITY(1,1),
    farmer_id           INT             NOT NULL,
    farm_code           VARCHAR(10)     NOT NULL,
    farm_name           NVARCHAR(200)   NOT NULL,
    plus_code           VARCHAR(20)     NOT NULL,
    latitude            DECIMAL(10,7)   NOT NULL,
    longitude           DECIMAL(10,7)   NOT NULL,
    elevation_m         INT             NOT NULL,
    soil_description    NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Farm_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Farm_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Farm PRIMARY KEY (farm_id),
    CONSTRAINT UQ_Farm_code UNIQUE (farm_code),
    CONSTRAINT FK_Farm_Farmer FOREIGN KEY (farmer_id) REFERENCES core.Farmer(farmer_id),
    CONSTRAINT CK_Farm_code CHECK (farm_code LIKE '[A-Za-z]%')
);
GO

-- ============================================================
-- core.Field
-- ============================================================
CREATE TABLE dbo.Field (
    field_id                    INT             NOT NULL IDENTITY(1,1),
    farm_id                     INT             NOT NULL,
    field_code                  VARCHAR(10)     NOT NULL,
    field_name                  NVARCHAR(200)   NOT NULL,
    full_field_code             VARCHAR(20)     NOT NULL,   -- FarmCode.FieldCode e.g. B.F1
    plus_code                   VARCHAR(20)     NULL,
    latitude                    DECIMAL(10,7)   NULL,
    longitude                   DECIMAL(10,7)   NULL,
    boundary_geojson            NVARCHAR(MAX)   NULL,
    area_sqm                    INT             NOT NULL,
    elevation_m                 INT             NULL,
    soil_type_id                INT             NULL,
    vehicle_access_code         VARCHAR(20)     NOT NULL,
        -- Full / LightVehicle / FootOnly / NoAccess
    rainfall_effectiveness_pct  TINYINT         NOT NULL CONSTRAINT DF_Field_rain DEFAULT 80,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Field_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Field_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Field PRIMARY KEY (field_id),
    CONSTRAINT UQ_Field_full_code UNIQUE (full_field_code),
    CONSTRAINT UQ_Field_code_per_farm UNIQUE (farm_id, field_code),
    CONSTRAINT FK_Field_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT FK_Field_SoilType FOREIGN KEY (soil_type_id) REFERENCES ref.SoilType(soil_type_id),
    CONSTRAINT CK_Field_code CHECK (field_code LIKE '[A-Za-z]%'),
    CONSTRAINT CK_Field_effectiveness CHECK (rainfall_effectiveness_pct BETWEEN 0 AND 100),
    CONSTRAINT CK_Field_vehicle CHECK (vehicle_access_code IN
        ('Full', 'LightVehicle', 'FootOnly', 'NoAccess'))
);
GO

-- ============================================================
-- core.FieldWaterSource
-- ============================================================
CREATE TABLE dbo.FieldWaterSource (
    field_water_source_id   INT             NOT NULL IDENTITY(1,1),
    field_id                INT             NOT NULL,
    water_source_code       VARCHAR(20)     NOT NULL,
    notes                   NVARCHAR(500)   NULL,
    is_primary              BIT             NOT NULL CONSTRAINT DF_FWS_primary DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_FWS_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_FWS_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_FieldWaterSource PRIMARY KEY (field_water_source_id),
    CONSTRAINT FK_FWS_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT CK_FWS_code CHECK (water_source_code IN ('None', 'River', 'Tap', 'Carried'))
);
GO

-- ============================================================
-- core.FieldSecurityRisk
-- ============================================================
CREATE TABLE dbo.FieldSecurityRisk (
    field_security_risk_id  INT             NOT NULL IDENTITY(1,1),
    field_id                INT             NOT NULL,
    risk_type_code          VARCHAR(30)     NOT NULL,
    severity_code           VARCHAR(10)     NOT NULL,
    description             NVARCHAR(500)   NULL,
    date_first_recorded     DATE            NOT NULL,
    resolved_at             DATETIME        NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_FSR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_FSR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_FieldSecurityRisk PRIMARY KEY (field_security_risk_id),
    CONSTRAINT FK_FSR_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT CK_FSR_type CHECK (risk_type_code IN
        ('CropTheft', 'EquipmentTheft', 'NPA', 'Wildlife', 'Other')),
    CONSTRAINT CK_FSR_severity CHECK (severity_code IN ('Low', 'Medium', 'High'))
);
GO

-- ============================================================
-- core.FieldSecurityMitigation
-- ============================================================
CREATE TABLE dbo.FieldSecurityMitigation (
    field_security_mitigation_id    INT             NOT NULL IDENTITY(1,1),
    field_id                        INT             NOT NULL,
    mitigation_type_code            VARCHAR(30)     NOT NULL,
    description                     NVARCHAR(500)   NULL,
    date_implemented                DATE            NOT NULL,
    responsible_person              NVARCHAR(200)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_FSM_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_FSM_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_FieldSecurityMitigation PRIMARY KEY (field_security_mitigation_id),
    CONSTRAINT FK_FSM_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT CK_FSM_type CHECK (mitigation_type_code IN
        ('OnSiteResidence', 'Fencing', 'Lighting', 'Guard', 'Other'))
);
GO

-- ============================================================
-- core.Plot
-- ============================================================
CREATE TABLE dbo.Plot (
    plot_id                     INT             NOT NULL IDENTITY(1,1),
    field_id                    INT             NOT NULL,
    farm_id                     INT             NOT NULL,   -- Denormalised for query convenience
    plot_number                 INT             NOT NULL,
    full_plot_code              VARCHAR(30)     NOT NULL,   -- e.g. B.F1.3
    plus_code                   VARCHAR(20)     NULL,
    latitude                    DECIMAL(10,7)   NULL,
    longitude                   DECIMAL(10,7)   NULL,
    boundary_geojson            NVARCHAR(MAX)   NULL,
    area_sqm                    INT             NOT NULL,
    elevation_m                 INT             NULL,
    slope_code                  VARCHAR(20)     NOT NULL,
    aspect_direction            VARCHAR(10)     NULL,
    soil_type_id                INT             NULL,       -- Overrides field-level if set
    water_access_override_code  VARCHAR(20)     NULL,       -- NULL = inherit from Field
    current_state_id            INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Plot_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Plot_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Plot PRIMARY KEY (plot_id),
    CONSTRAINT UQ_Plot_full_code UNIQUE (full_plot_code),
    CONSTRAINT UQ_Plot_number_per_field UNIQUE (field_id, plot_number),
    CONSTRAINT FK_Plot_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT FK_Plot_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT FK_Plot_SoilType FOREIGN KEY (soil_type_id) REFERENCES ref.SoilType(soil_type_id),
    CONSTRAINT FK_Plot_State FOREIGN KEY (current_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT CK_Plot_slope CHECK (slope_code IN
        ('Flat', 'Gentle', 'Moderate', 'Steep', 'VerySteep')),
    CONSTRAINT CK_Plot_area CHECK (area_sqm > 0)
);
GO

CREATE INDEX IX_Plot_field ON core.Plot (field_id);
CREATE INDEX IX_Plot_farm  ON core.Plot (farm_id);
GO

-- ============================================================
-- core.PlotRiskFactor
-- ============================================================
CREATE TABLE dbo.PlotRiskFactor (
    plot_risk_factor_id     INT             NOT NULL IDENTITY(1,1),
    plot_id                 INT             NOT NULL,
    risk_type_code          VARCHAR(30)     NOT NULL,
    severity_rating         TINYINT         NOT NULL,
    description             NVARCHAR(500)   NULL,
    date_first_recorded     DATE            NOT NULL,
    resolved_at             DATETIME        NULL,
    recorded_by             INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_PRF_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_PRF_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_PlotRiskFactor PRIMARY KEY (plot_risk_factor_id),
    CONSTRAINT FK_PRF_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_PRF_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_PRF_severity CHECK (severity_rating BETWEEN 1 AND 5),
    CONSTRAINT CK_PRF_type CHECK (risk_type_code IN (
        'PestPressure', 'DiseasePressure', 'WindExposure',
        'FloodingRisk', 'ErosionRisk', 'DroughtRisk', 'TopographicalHazard'))
);
GO

-- ============================================================
-- core.SoilAnalysis
-- ============================================================
CREATE TABLE dbo.SoilAnalysis (
    soil_analysis_id    INT             NOT NULL IDENTITY(1,1),
    plot_id             INT             NOT NULL,
    analysis_date       DATE            NOT NULL,
    ph                  DECIMAL(4,2)    NULL,
    nitrogen_pct        DECIMAL(5,3)    NULL,
    phosphorus_ppm      DECIMAL(8,3)    NULL,
    potassium_ppm       DECIMAL(8,3)    NULL,
    organic_matter_pct  DECIMAL(5,3)    NULL,
    notes               NVARCHAR(500)   NULL,
    recorded_by         INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_SA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_SA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_SoilAnalysis PRIMARY KEY (soil_analysis_id),
    CONSTRAINT FK_SA_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_SA_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.Crop
-- ============================================================
CREATE TABLE dbo.Crop (
    crop_id                 INT             NOT NULL IDENTITY(1,1),
    common_name_key         VARCHAR(100)    NOT NULL,
    scientific_name         NVARCHAR(200)   NULL,
    crop_category_code      VARCHAR(30)     NOT NULL,
    typical_growth_days     INT             NULL,
    agronomic_notes_key     VARCHAR(100)    NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Crop_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Crop_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Crop PRIMARY KEY (crop_id),
    CONSTRAINT CK_Crop_category CHECK (crop_category_code IN
        ('Fruit', 'Vegetable', 'RootCrop', 'Legume', 'Cereal', 'Other'))
);
GO

-- ============================================================
-- core.Equipment
-- ============================================================
CREATE TABLE dbo.Equipment (
    equipment_id            INT             NOT NULL IDENTITY(1,1),
    farm_id                 INT             NOT NULL,
    equipment_name          NVARCHAR(200)   NOT NULL,
    equipment_type_code     VARCHAR(30)     NOT NULL,
    operational_status_code VARCHAR(20)     NOT NULL CONSTRAINT DF_Equip_status DEFAULT 'Operational',
    downtime_reason         NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Equip_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Equip_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Equipment PRIMARY KEY (equipment_id),
    CONSTRAINT FK_Equipment_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT CK_Equipment_status CHECK (operational_status_code IN
        ('Operational', 'Downtime', 'Maintenance'))
);
GO
```

---

## 8. Schema: know — Knowledge Base

```sql
-- ============================================================
-- know.Blueprint
-- ============================================================
CREATE TABLE dbo.Blueprint (
    blueprint_id                    INT             NOT NULL IDENTITY(1,1),
    crop_id                         INT             NOT NULL,
    blueprint_name                  NVARCHAR(200)   NOT NULL,
    version_number                  INT             NOT NULL CONSTRAINT DF_BP_ver DEFAULT 1,
    parent_blueprint_id             INT             NULL,
    lifecycle_state_id              INT             NOT NULL,
    agronomic_approach_code         VARCHAR(30)     NOT NULL,
    target_conditions               NVARCHAR(500)   NULL,
    expected_yield_min_kg_per_sqm   DECIMAL(10,4)   NULL,
    expected_yield_max_kg_per_sqm   DECIMAL(10,4)   NULL,
    is_seed_blueprint               BIT             NOT NULL CONSTRAINT DF_BP_seed DEFAULT 0,
    pending_field_validation        BIT             NOT NULL CONSTRAINT DF_BP_pfv DEFAULT 1,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BP_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BP_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Blueprint PRIMARY KEY (blueprint_id),
    CONSTRAINT FK_Blueprint_Crop FOREIGN KEY (crop_id) REFERENCES core.Crop(crop_id),
    CONSTRAINT FK_Blueprint_State FOREIGN KEY (lifecycle_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT FK_Blueprint_Parent FOREIGN KEY (parent_blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT CK_Blueprint_approach CHECK (agronomic_approach_code IN
        ('Conventional', 'LowInput', 'Regenerative', 'Other'))
);
GO

-- ============================================================
-- know.BlueprintGrowthStage
-- ============================================================
CREATE TABLE dbo.BlueprintGrowthStage (
    growth_stage_id         INT             NOT NULL IDENTITY(1,1),
    blueprint_id            INT             NOT NULL,
    stage_code              VARCHAR(30)     NOT NULL,
    stage_name_key          VARCHAR(100)    NOT NULL,
    start_day_from_planting INT             NOT NULL,
    end_day_from_planting   INT             NOT NULL,
    sequence_order          INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BGS_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BGS_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintGrowthStage PRIMARY KEY (growth_stage_id),
    CONSTRAINT FK_BGS_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT CK_BGS_stage CHECK (stage_code IN
        ('Seedling', 'Vegetative', 'Flowering', 'Fruiting', 'Maturation')),
    CONSTRAINT CK_BGS_days CHECK (end_day_from_planting > start_day_from_planting)
);
GO

-- ============================================================
-- know.BlueprintCWRSchedule
-- Crop Water Requirement per growth stage
-- ============================================================
CREATE TABLE dbo.BlueprintCWRSchedule (
    blueprint_cwr_id    INT             NOT NULL IDENTITY(1,1),
    blueprint_id        INT             NOT NULL,
    growth_stage_id     INT             NOT NULL,
    cwr_mm_per_day      DECIMAL(6,2)    NOT NULL,   -- mm/day = L/m²/day
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BCWR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BCWR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintCWRSchedule PRIMARY KEY (blueprint_cwr_id),
    CONSTRAINT UQ_BCWR UNIQUE (blueprint_id, growth_stage_id),
    CONSTRAINT FK_BCWR_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT FK_BCWR_Stage FOREIGN KEY (growth_stage_id)
        REFERENCES know.BlueprintGrowthStage(growth_stage_id),
    CONSTRAINT CK_BCWR_value CHECK (cwr_mm_per_day >= 0)
);
GO

-- ============================================================
-- know.BlueprintActivity
-- ============================================================
CREATE TABLE dbo.BlueprintActivity (
    blueprint_activity_id   INT             NOT NULL IDENTITY(1,1),
    blueprint_id            INT             NOT NULL,
    activity_type_code      VARCHAR(30)     NOT NULL,
    name_key                VARCHAR(100)    NOT NULL,
    day_from_planting       INT             NOT NULL,
    duration_hours          DECIMAL(5,2)    NULL,
    required_role_id        INT             NOT NULL,
    is_conditional          BIT             NOT NULL CONSTRAINT DF_BA_cond DEFAULT 0,
    condition_description   NVARCHAR(500)   NULL,
    notes_key               VARCHAR(100)    NULL,
    requires_photo_evidence BIT             NOT NULL CONSTRAINT DF_BA_photo DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintActivity PRIMARY KEY (blueprint_activity_id),
    CONSTRAINT FK_BA_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT FK_BA_Role FOREIGN KEY (required_role_id) REFERENCES ref.Role(role_id)
);
GO

-- ============================================================
-- know.BlueprintInputSchedule
-- ============================================================
CREATE TABLE dbo.BlueprintInputSchedule (
    blueprint_input_id          INT             NOT NULL IDENTITY(1,1),
    blueprint_id                INT             NOT NULL,
    blueprint_activity_id       INT             NULL,
    input_type_code             VARCHAR(30)     NOT NULL,
    input_name_key              VARCHAR(100)    NOT NULL,
    application_rate_per_sqm    DECIMAL(10,4)   NULL,
    unit_code                   VARCHAR(20)     NOT NULL,
    day_from_planting           INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BIS_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BIS_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintInputSchedule PRIMARY KEY (blueprint_input_id),
    CONSTRAINT FK_BIS_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT FK_BIS_Activity FOREIGN KEY (blueprint_activity_id)
        REFERENCES know.BlueprintActivity(blueprint_activity_id)
);
GO

-- ============================================================
-- know.BlueprintPestMonitorSchedule
-- ============================================================
CREATE TABLE dbo.BlueprintPestMonitorSchedule (
    blueprint_pest_monitor_id   INT             NOT NULL IDENTITY(1,1),
    blueprint_id                INT             NOT NULL,
    pest_or_disease_name_key    VARCHAR(100)    NOT NULL,
    day_from_planting           INT             NOT NULL,
    monitoring_notes_key        VARCHAR(100)    NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BPM_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BPM_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintPestMonitorSchedule PRIMARY KEY (blueprint_pest_monitor_id),
    CONSTRAINT FK_BPM_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id)
);
GO

-- ============================================================
-- know.BlueprintModerator
-- Junction: Blueprint to Moderator user assignments
-- ============================================================
CREATE TABLE dbo.BlueprintModerator (
    blueprint_moderator_id  INT             NOT NULL IDENTITY(1,1),
    blueprint_id            INT             NOT NULL,
    user_id                 INT             NOT NULL,
    assigned_at             DATETIME        NOT NULL,
    assigned_by             INT             NOT NULL,
    action_code             VARCHAR(20)     NULL,
        -- Approved / Rejected / RevisionRequested
    action_at               DATETIME        NULL,
    action_notes            NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_BM_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_BM_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_BlueprintModerator PRIMARY KEY (blueprint_moderator_id),
    CONSTRAINT FK_BM_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT FK_BM_User FOREIGN KEY (user_id) REFERENCES ref.[User](user_id),
    CONSTRAINT FK_BM_AssignedBy FOREIGN KEY (assigned_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_BM_action CHECK (action_code IN
        ('Approved', 'Rejected', 'RevisionRequested') OR action_code IS NULL)
);
GO

-- ============================================================
-- know.AgrochemicalIngredient
-- ============================================================
CREATE TABLE dbo.AgrochemicalIngredient (
    ingredient_id           INT             NOT NULL IDENTITY(1,1),
    ingredient_name         NVARCHAR(200)   NOT NULL,
    mode_of_action          NVARCHAR(200)   NULL,
    mode_of_action_code     VARCHAR(30)     NULL,
    resistance_threshold    TINYINT         NULL,   -- Applications per season before warning
    data_source             NVARCHAR(200)   NOT NULL,
    data_version_date       DATE            NOT NULL,
    last_reviewed_date      DATE            NULL,
    has_data_gaps           BIT             NOT NULL CONSTRAINT DF_AI_gaps DEFAULT 0,
    data_gap_notes          NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_AI_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_AI_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_AgrochemicalIngredient PRIMARY KEY (ingredient_id)
);
GO

-- ============================================================
-- know.AgrochemicalBrand
-- ============================================================
CREATE TABLE dbo.AgrochemicalBrand (
    brand_id            INT             NOT NULL IDENTITY(1,1),
    ingredient_id       INT             NOT NULL,
    brand_name          NVARCHAR(200)   NOT NULL,
    manufacturer        NVARCHAR(200)   NULL,
    formulation_type    NVARCHAR(100)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_AB_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_AB_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_AgrochemicalBrand PRIMARY KEY (brand_id),
    CONSTRAINT FK_AB_Ingredient FOREIGN KEY (ingredient_id)
        REFERENCES know.AgrochemicalIngredient(ingredient_id)
);
GO

-- ============================================================
-- know.IngredientCropPestRegistration
-- ============================================================
CREATE TABLE dbo.IngredientCropPestRegistration (
    registration_id         INT             NOT NULL IDENTITY(1,1),
    ingredient_id           INT             NOT NULL,
    crop_id                 INT             NOT NULL,
    pest_or_disease_name    NVARCHAR(200)   NOT NULL,
    application_rate_min    DECIMAL(10,4)   NULL,
    application_rate_max    DECIMAL(10,4)   NULL,
    application_rate_unit   VARCHAR(20)     NULL,
    application_method      NVARCHAR(200)   NULL,
    phi_days                INT             NULL,
    rei_hours               INT             NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_ICPR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_ICPR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_IngredientCropPestRegistration PRIMARY KEY (registration_id),
    CONSTRAINT FK_ICPR_Ingredient FOREIGN KEY (ingredient_id)
        REFERENCES know.AgrochemicalIngredient(ingredient_id),
    CONSTRAINT FK_ICPR_Crop FOREIGN KEY (crop_id) REFERENCES core.Crop(crop_id)
);
GO

-- ============================================================
-- know.InputPriceList
-- ============================================================
CREATE TABLE dbo.InputPriceList (
    input_price_id      INT             NOT NULL IDENTITY(1,1),
    input_type_code     VARCHAR(30)     NOT NULL,
    input_name_key      VARCHAR(100)    NOT NULL,
    unit_code           VARCHAR(20)     NOT NULL,
    unit_price_php      DECIMAL(10,2)   NOT NULL,
    effective_from      DATE            NOT NULL,
    effective_to        DATE            NULL,       -- NULL = current price
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_IPL_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_IPL_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_InputPriceList PRIMARY KEY (input_price_id)
);
GO

-- ============================================================
-- know.MarketPriceReference
-- ============================================================
CREATE TABLE dbo.MarketPriceReference (
    market_price_id     INT             NOT NULL IDENTITY(1,1),
    crop_id             INT             NOT NULL,
    price_per_kg_php    DECIMAL(10,2)   NOT NULL,
    effective_from      DATE            NOT NULL,
    effective_to        DATE            NULL,       -- NULL = current price
    notes               NVARCHAR(200)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_MPR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_MPR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_MarketPriceReference PRIMARY KEY (market_price_id),
    CONSTRAINT FK_MPR_Crop FOREIGN KEY (crop_id) REFERENCES core.Crop(crop_id)
);
GO
```

---

## 9. Schema: core — Operational Planning (continued)

```sql
-- ============================================================
-- core.CropPlan
-- ============================================================
CREATE TABLE dbo.CropPlan (
    crop_plan_id                INT             NOT NULL IDENTITY(1,1),
    blueprint_id                INT             NOT NULL,
    farm_id                     INT             NOT NULL,
    plan_name                   NVARCHAR(200)   NOT NULL,
    planned_start_date          DATE            NOT NULL,
    target_harvest_date         DATE            NOT NULL,
    current_state_id            INT             NOT NULL,
    nominal_profitability_php   DECIMAL(14,2)   NULL,
    cancellation_reason         NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_CP_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_CP_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_CropPlan PRIMARY KEY (crop_plan_id),
    CONSTRAINT FK_CropPlan_Blueprint FOREIGN KEY (blueprint_id)
        REFERENCES know.Blueprint(blueprint_id),
    CONSTRAINT FK_CropPlan_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT FK_CropPlan_State FOREIGN KEY (current_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT CK_CropPlan_dates CHECK (target_harvest_date > planned_start_date)
);
GO

CREATE INDEX IX_CropPlan_farm  ON core.CropPlan (farm_id);
CREATE INDEX IX_CropPlan_state ON core.CropPlan (current_state_id);
GO

-- ============================================================
-- core.PlotAllocation
-- ============================================================
CREATE TABLE dbo.PlotAllocation (
    plot_allocation_id  INT         NOT NULL IDENTITY(1,1),
    crop_plan_id        INT         NOT NULL,
    plot_id             INT         NOT NULL,
    allocated_area_sqm  INT         NULL,       -- NULL = full plot
    allocated_pct       TINYINT     NULL,       -- 0–100, alternative to area
    start_date          DATE        NOT NULL,
    expected_end_date   DATE        NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_PA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_PA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_PlotAllocation PRIMARY KEY (plot_allocation_id),
    CONSTRAINT FK_PA_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_PA_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT CK_PA_pct CHECK (allocated_pct IS NULL OR allocated_pct BETWEEN 1 AND 100),
    CONSTRAINT CK_PA_dates CHECK (expected_end_date > start_date)
);
GO

-- ============================================================
-- core.CropPlanActivity
-- ============================================================
CREATE TABLE dbo.CropPlanActivity (
    crop_plan_activity_id   INT             NOT NULL IDENTITY(1,1),
    crop_plan_id            INT             NOT NULL,
    plot_id                 INT             NULL,
    blueprint_activity_id   INT             NULL,   -- NULL = unplanned intervention
    activity_type_code      VARCHAR(30)     NOT NULL,
    activity_date           DATE            NOT NULL,
    is_planned              BIT             NOT NULL,
    operator_user_id        INT             NULL,
    notes                   NVARCHAR(1000)  NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_CPA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_CPA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_CropPlanActivity PRIMARY KEY (crop_plan_activity_id),
    CONSTRAINT FK_CPA_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_CPA_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_CPA_BPActivity FOREIGN KEY (blueprint_activity_id)
        REFERENCES know.BlueprintActivity(blueprint_activity_id),
    CONSTRAINT FK_CPA_Operator FOREIGN KEY (operator_user_id) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.PestDiseaseObservation
-- ============================================================
CREATE TABLE dbo.PestDiseaseObservation (
    observation_id                  INT             NOT NULL IDENTITY(1,1),
    crop_plan_id                    INT             NOT NULL,
    plot_id                         INT             NOT NULL,
    observation_date                DATE            NOT NULL,
    pest_or_disease_name_key        VARCHAR(100)    NOT NULL,
    severity_rating                 TINYINT         NOT NULL,
    affected_area_sqm               INT             NULL,
    recorded_by                     INT             NOT NULL,
    tds_query_raised                BIT             NOT NULL CONSTRAINT DF_PDO_tds DEFAULT 0,
    risk_profile_update_flagged     BIT             NOT NULL CONSTRAINT DF_PDO_rpuf DEFAULT 0,
    notes                           NVARCHAR(1000)  NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_PDO_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_PDO_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_PestDiseaseObservation PRIMARY KEY (observation_id),
    CONSTRAINT FK_PDO_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_PDO_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_PDO_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_PDO_severity CHECK (severity_rating BETWEEN 1 AND 5)
);
GO

-- ============================================================
-- core.ChemicalApplication
-- ============================================================
CREATE TABLE dbo.ChemicalApplication (
    chemical_application_id     INT             NOT NULL IDENTITY(1,1),
    crop_plan_activity_id       INT             NOT NULL,
    plot_id                     INT             NOT NULL,
    ingredient_id               INT             NOT NULL,
    brand_id                    INT             NULL,
    application_date            DATE            NOT NULL,
    application_rate_per_sqm    DECIMAL(10,4)   NOT NULL,
    volume_prepared_litres      DECIMAL(8,2)    NULL,
    area_treated_sqm            INT             NOT NULL,
    operator_user_id            INT             NOT NULL,
    phi_end_date                DATE            NOT NULL,   -- Calculated by SP
    phi_conflict_flagged        BIT             NOT NULL CONSTRAINT DF_CA_phi DEFAULT 0,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_CA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_CA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_ChemicalApplication PRIMARY KEY (chemical_application_id),
    CONSTRAINT FK_CA_Activity FOREIGN KEY (crop_plan_activity_id)
        REFERENCES core.CropPlanActivity(crop_plan_activity_id),
    CONSTRAINT FK_CA_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_CA_Ingredient FOREIGN KEY (ingredient_id)
        REFERENCES know.AgrochemicalIngredient(ingredient_id),
    CONSTRAINT FK_CA_Brand FOREIGN KEY (brand_id)
        REFERENCES know.AgrochemicalBrand(brand_id),
    CONSTRAINT FK_CA_Operator FOREIGN KEY (operator_user_id) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.HarvestEvent
-- ============================================================
CREATE TABLE dbo.HarvestEvent (
    harvest_event_id        INT             NOT NULL IDENTITY(1,1),
    crop_plan_id            INT             NOT NULL,
    plot_id                 INT             NOT NULL,
    harvest_date            DATE            NOT NULL,
    quantity_kg             DECIMAL(10,3)   NOT NULL,
    quality_grade           TINYINT         NOT NULL,   -- 1 (premium) to 5 (reject)
    recorded_by             INT             NOT NULL,
    yield_out_of_range      BIT             NOT NULL CONSTRAINT DF_HE_oor DEFAULT 0,
    yield_explanation       NVARCHAR(500)   NULL,
    notes                   NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_HE_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_HE_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_HarvestEvent PRIMARY KEY (harvest_event_id),
    CONSTRAINT FK_HE_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_HE_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_HE_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_HE_grade CHECK (quality_grade BETWEEN 1 AND 5),
    CONSTRAINT CK_HE_qty CHECK (quantity_kg > 0)
);
GO

-- ============================================================
-- core.SalesTransaction
-- ============================================================
CREATE TABLE dbo.SalesTransaction (
    sales_transaction_id    INT             NOT NULL IDENTITY(1,1),
    crop_plan_id            INT             NOT NULL,
    transaction_date        DATE            NOT NULL,
    buyer_name              NVARCHAR(200)   NOT NULL,
    quantity_kg             DECIMAL(10,3)   NOT NULL,
    unit_price_php          DECIMAL(10,2)   NOT NULL,
    total_value_php         DECIMAL(14,2)   NOT NULL,   -- Calculated: qty × unit_price
    recorded_by             INT             NOT NULL,
    notes                   NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_ST2_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_ST2_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_SalesTransaction PRIMARY KEY (sales_transaction_id),
    CONSTRAINT FK_ST2_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_ST2_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_ST2_qty CHECK (quantity_kg > 0),
    CONSTRAINT CK_ST2_price CHECK (unit_price_php > 0)
);
GO
```

---

## 10. Schema: core — Job Queue

```sql
-- ============================================================
-- core.FarmWorker
-- ============================================================
CREATE TABLE dbo.FarmWorker (
    farm_worker_id          INT             NOT NULL IDENTITY(1,1),
    user_id                 INT             NULL,       -- NULL = no system account
    farm_id                 INT             NOT NULL,
    worker_name             NVARCHAR(200)   NOT NULL,
    employment_type_code    VARCHAR(20)     NOT NULL,
    day_rate_php            DECIMAL(8,2)    NULL,       -- Required for Casual
    notification_method_code VARCHAR(20)    NOT NULL CONSTRAINT DF_FW_notif DEFAULT 'InApp',
    contact_details         NVARCHAR(200)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_FW_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_FW_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_FarmWorker PRIMARY KEY (farm_worker_id),
    CONSTRAINT UQ_FarmWorker_user UNIQUE (user_id),    -- One worker record per user
    CONSTRAINT FK_FarmWorker_User FOREIGN KEY (user_id) REFERENCES ref.[User](user_id),
    CONSTRAINT FK_FarmWorker_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT CK_FW_employment CHECK (employment_type_code IN ('Permanent', 'Casual', 'Family')),
    CONSTRAINT CK_FW_notification CHECK (notification_method_code IN ('InApp', 'SMS', 'WhatsApp'))
);
GO

-- ============================================================
-- core.FarmWorkerRole
-- ============================================================
CREATE TABLE dbo.FarmWorkerRole (
    farm_worker_role_id INT         NOT NULL IDENTITY(1,1),
    farm_worker_id      INT         NOT NULL,
    role_id             INT         NOT NULL,
    assigned_at         DATETIME    NOT NULL,
    assigned_by         INT         NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_FWR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_FWR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_FarmWorkerRole PRIMARY KEY (farm_worker_role_id),
    CONSTRAINT UQ_FarmWorkerRole UNIQUE (farm_worker_id, role_id),
    CONSTRAINT FK_FWR_Worker FOREIGN KEY (farm_worker_id)
        REFERENCES core.FarmWorker(farm_worker_id),
    CONSTRAINT FK_FWR_Role FOREIGN KEY (role_id) REFERENCES ref.Role(role_id),
    CONSTRAINT FK_FWR_AssignedBy FOREIGN KEY (assigned_by) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.Job
-- ============================================================
CREATE TABLE dbo.Job (
    job_id                  INT             NOT NULL IDENTITY(1,1),
    job_reference           VARCHAR(30)     NOT NULL,   -- e.g. JOB-2026-00001
    crop_plan_id            INT             NULL,
    farm_id                 INT             NOT NULL,
    field_id                INT             NULL,
    plot_id                 INT             NULL,
    blueprint_activity_id   INT             NULL,
    job_type_code           VARCHAR(30)     NOT NULL,
    description             NVARCHAR(500)   NOT NULL,
    required_role_id        INT             NOT NULL,
    scheduled_date          DATE            NOT NULL,
    priority_code           VARCHAR(10)     NOT NULL CONSTRAINT DF_Job_pri DEFAULT 'Normal',
    current_state_id        INT             NOT NULL,
    assigned_worker_id      INT             NULL,
    assigned_at             DATETIME        NULL,
    completed_at            DATETIME        NULL,
    actual_duration_hours   DECIMAL(5,2)    NULL,
    requires_photo_evidence BIT             NOT NULL CONSTRAINT DF_Job_photo DEFAULT 0,
    generation_source_code  VARCHAR(20)     NOT NULL,
    rejection_reason        NVARCHAR(500)   NULL,
    predecessor_job_id      INT             NULL,       -- Self-referencing dependency chain
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_Job_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_Job_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_Job PRIMARY KEY (job_id),
    CONSTRAINT UQ_Job_reference UNIQUE (job_reference),
    CONSTRAINT FK_Job_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_Job_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT FK_Job_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT FK_Job_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_Job_BPActivity FOREIGN KEY (blueprint_activity_id)
        REFERENCES know.BlueprintActivity(blueprint_activity_id),
    CONSTRAINT FK_Job_Role FOREIGN KEY (required_role_id) REFERENCES ref.Role(role_id),
    CONSTRAINT FK_Job_State FOREIGN KEY (current_state_id) REFERENCES ref.State(state_id),
    CONSTRAINT FK_Job_Worker FOREIGN KEY (assigned_worker_id)
        REFERENCES core.FarmWorker(farm_worker_id),
    CONSTRAINT FK_Job_Predecessor FOREIGN KEY (predecessor_job_id)
        REFERENCES core.Job(job_id),
    CONSTRAINT CK_Job_priority CHECK (priority_code IN ('Low', 'Normal', 'High', 'Urgent')),
    CONSTRAINT CK_Job_source CHECK (generation_source_code IN
        ('Blueprint', 'StateTransition', 'Alert', 'Manual'))
);
GO

CREATE INDEX IX_Job_farm     ON core.Job (farm_id, scheduled_date);
CREATE INDEX IX_Job_state    ON core.Job (current_state_id);
CREATE INDEX IX_Job_worker   ON core.Job (assigned_worker_id);
CREATE INDEX IX_Job_cropplan ON core.Job (crop_plan_id);
GO

-- ============================================================
-- core.JobWorkerAssignment
-- Supports multiple workers assigned to a single Job
-- ============================================================
CREATE TABLE dbo.JobWorkerAssignment (
    job_worker_assignment_id    INT         NOT NULL IDENTITY(1,1),
    job_id                      INT         NOT NULL,
    farm_worker_id              INT         NOT NULL,
    assigned_at                 DATETIME    NOT NULL,
    assigned_by                 INT         NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_JWA_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_JWA_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_JobWorkerAssignment PRIMARY KEY (job_worker_assignment_id),
    CONSTRAINT UQ_JWA UNIQUE (job_id, farm_worker_id),
    CONSTRAINT FK_JWA_Job FOREIGN KEY (job_id) REFERENCES core.Job(job_id),
    CONSTRAINT FK_JWA_Worker FOREIGN KEY (farm_worker_id)
        REFERENCES core.FarmWorker(farm_worker_id),
    CONSTRAINT FK_JWA_AssignedBy FOREIGN KEY (assigned_by) REFERENCES ref.[User](user_id)
);
GO

-- ============================================================
-- core.JobEvidenceRecord
-- ============================================================
CREATE TABLE dbo.JobEvidenceRecord (
    job_evidence_id         INT             NOT NULL IDENTITY(1,1),
    job_id                  INT             NOT NULL,
    stage_code              VARCHAR(10)     NOT NULL,   -- Before / During / After
    image_storage_path      NVARCHAR(500)   NOT NULL,
    capture_timestamp       DATETIME        NOT NULL,
    gps_latitude            DECIMAL(10,7)   NULL,
    gps_longitude           DECIMAL(10,7)   NULL,
    submitted_by_user_id    INT             NOT NULL,
    source_type_code        VARCHAR(20)     NOT NULL CONSTRAINT DF_JER_src DEFAULT 'InApp',
    notes                   NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_JER_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_JER_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_JobEvidenceRecord PRIMARY KEY (job_evidence_id),
    CONSTRAINT FK_JER_Job FOREIGN KEY (job_id) REFERENCES core.Job(job_id),
    CONSTRAINT FK_JER_User FOREIGN KEY (submitted_by_user_id) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_JER_stage CHECK (stage_code IN ('Before', 'During', 'After')),
    CONSTRAINT CK_JER_source CHECK (source_type_code IN ('InApp', 'WhatsApp', 'SMS'))
);
GO
```

---

## 11. Schema: water — Water Management

```sql
-- ============================================================
-- water.WeatherObservation
-- ============================================================
CREATE TABLE dbo.WeatherObservation (
    weather_observation_id  INT             NOT NULL IDENTITY(1,1),
    farm_id                 INT             NOT NULL,
    field_id                INT             NULL,   -- NULL = farm-level observation
    plot_id                 INT             NULL,   -- NULL unless plot-specific
    observation_date        DATE            NOT NULL,
    rainfall_mm             DECIMAL(6,2)    NULL,
    wind_strength_code      VARCHAR(20)     NULL,
    wind_direction          VARCHAR(10)     NULL,
    temperature_c           DECIMAL(5,2)    NULL,
    notable_event           NVARCHAR(500)   NULL,
    recorded_by             INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_WO_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_WO_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_WeatherObservation PRIMARY KEY (weather_observation_id),
    CONSTRAINT FK_WO_Farm FOREIGN KEY (farm_id) REFERENCES core.Farm(farm_id),
    CONSTRAINT FK_WO_Field FOREIGN KEY (field_id) REFERENCES core.Field(field_id),
    CONSTRAINT FK_WO_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_WO_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_WO_wind CHECK (wind_strength_code IN
        ('Calm', 'Light', 'Moderate', 'Strong', 'VeryStrong') OR wind_strength_code IS NULL),
    CONSTRAINT CK_WO_rain CHECK (rainfall_mm IS NULL OR rainfall_mm >= 0)
);
GO

CREATE INDEX IX_WO_farm_date ON water.WeatherObservation (farm_id, observation_date);
GO

-- ============================================================
-- water.SoilMoistureReading
-- ============================================================
CREATE TABLE dbo.SoilMoistureReading (
    soil_moisture_reading_id    INT             NOT NULL IDENTITY(1,1),
    plot_id                     INT             NOT NULL,
    reading_timestamp           DATETIME        NOT NULL,
    depth_cm                    INT             NOT NULL,
    moisture_pct                DECIMAL(5,2)    NOT NULL,
    source_type_code            VARCHAR(20)     NOT NULL CONSTRAINT DF_SMR_src DEFAULT 'Manual',
    sensor_id                   NVARCHAR(100)   NULL,   -- For future automated sensor
    recorded_by                 INT             NULL,   -- NULL if automated
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_SMR_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_SMR_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_SoilMoistureReading PRIMARY KEY (soil_moisture_reading_id),
    CONSTRAINT FK_SMR_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_SMR_User FOREIGN KEY (recorded_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_SMR_source CHECK (source_type_code IN ('Manual', 'Sensor')),
    CONSTRAINT CK_SMR_moisture CHECK (moisture_pct BETWEEN 0 AND 100),
    CONSTRAINT CK_SMR_depth CHECK (depth_cm > 0)
);
GO

CREATE INDEX IX_SMR_plot_time ON water.SoilMoistureReading (plot_id, reading_timestamp);
GO

-- ============================================================
-- water.PlotWaterThreshold
-- Field capacity and wilting point per Plot
-- ============================================================
CREATE TABLE dbo.PlotWaterThreshold (
    plot_water_threshold_id INT             NOT NULL IDENTITY(1,1),
    plot_id                 INT             NOT NULL,
    field_capacity_pct      DECIMAL(5,2)    NULL,
    wilting_point_pct       DECIMAL(5,2)    NULL,
    notes                   NVARCHAR(500)   NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_PWT_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_PWT_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_PlotWaterThreshold PRIMARY KEY (plot_water_threshold_id),
    CONSTRAINT UQ_PWT_plot UNIQUE (plot_id),
    CONSTRAINT FK_PWT_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT CK_PWT_fc CHECK (field_capacity_pct IS NULL OR
        field_capacity_pct BETWEEN 0 AND 100),
    CONSTRAINT CK_PWT_wp CHECK (wilting_point_pct IS NULL OR
        wilting_point_pct BETWEEN 0 AND 100)
);
GO

-- ============================================================
-- water.IrrigationDeficitLog
-- Calculated water balance snapshots per CropPlan per Plot
-- ============================================================
CREATE TABLE dbo.IrrigationDeficitLog (
    irrigation_deficit_log_id           INT             NOT NULL IDENTITY(1,1),
    crop_plan_id                        INT             NOT NULL,
    plot_id                             INT             NOT NULL,
    calculation_date                    DATE            NOT NULL,
    cumulative_cwr_mm                   DECIMAL(10,2)   NOT NULL,
    cumulative_effective_rainfall_mm    DECIMAL(10,2)   NOT NULL,
    soil_moisture_buffer_mm             DECIMAL(10,2)   NULL,
    deficit_mm                          DECIMAL(10,2)   NOT NULL,
    crop_vigour_score                   TINYINT         NULL,   -- 1–5 operator assessment
    irrigation_job_generated            BIT             NOT NULL CONSTRAINT DF_IDL_job DEFAULT 0,
    recommended_volume_litres           DECIMAL(10,2)   NULL,
    calculated_by                       INT             NOT NULL,
    -- [STANDARD AUDIT COLUMNS]
    created_by  INT      NOT NULL,
    created_at  DATETIME NOT NULL CONSTRAINT DF_IDL_cat DEFAULT GETUTCDATE(),
    modified_by INT      NOT NULL,
    modified_at DATETIME NOT NULL CONSTRAINT DF_IDL_mat DEFAULT GETUTCDATE(),
    deleted_at  DATETIME NULL,

    CONSTRAINT PK_IrrigationDeficitLog PRIMARY KEY (irrigation_deficit_log_id),
    CONSTRAINT FK_IDL_CropPlan FOREIGN KEY (crop_plan_id) REFERENCES core.CropPlan(crop_plan_id),
    CONSTRAINT FK_IDL_Plot FOREIGN KEY (plot_id) REFERENCES core.Plot(plot_id),
    CONSTRAINT FK_IDL_User FOREIGN KEY (calculated_by) REFERENCES ref.[User](user_id),
    CONSTRAINT CK_IDL_vigour CHECK (crop_vigour_score IS NULL OR
        crop_vigour_score BETWEEN 1 AND 5)
);
GO

CREATE INDEX IX_IDL_cropplan ON water.IrrigationDeficitLog (crop_plan_id, calculation_date);
GO
```

---

## 12. Table Inventory

| Schema | Table | Group |
|---|---|---|
| ref | User | Access Control |
| ref | Role | Access Control |
| ref | Action | Access Control |
| ref | RoleAction | Access Control |
| ref | UserRole | Access Control |
| ref | State | State Machine |
| ref | StateTransition | State Machine |
| ref | SoilType | Reference |
| cfg | LocalisedText | Configuration |
| cfg | SystemConfig | Configuration |
| audit | AuditLog | Audit |
| audit | StateTransitionLog | Audit |
| core | Farmer | Organisation |
| core | Farm | Organisation |
| core | Field | Organisation |
| core | FieldWaterSource | Organisation |
| core | FieldSecurityRisk | Organisation |
| core | FieldSecurityMitigation | Organisation |
| core | Plot | Organisation |
| core | PlotRiskFactor | Organisation |
| core | SoilAnalysis | Organisation |
| core | Crop | Master Data |
| core | Equipment | Master Data |
| core | CropPlan | Operational |
| core | PlotAllocation | Operational |
| core | CropPlanActivity | Operational |
| core | PestDiseaseObservation | Operational |
| core | ChemicalApplication | Operational |
| core | HarvestEvent | Operational |
| core | SalesTransaction | Operational |
| core | FarmWorker | Workforce |
| core | FarmWorkerRole | Workforce |
| core | Job | Job Queue |
| core | JobWorkerAssignment | Job Queue |
| core | JobEvidenceRecord | Job Queue |
| know | Blueprint | Knowledge Base |
| know | BlueprintGrowthStage | Knowledge Base |
| know | BlueprintCWRSchedule | Knowledge Base |
| know | BlueprintActivity | Knowledge Base |
| know | BlueprintInputSchedule | Knowledge Base |
| know | BlueprintPestMonitorSchedule | Knowledge Base |
| know | BlueprintModerator | Knowledge Base |
| know | AgrochemicalIngredient | Knowledge Base |
| know | AgrochemicalBrand | Knowledge Base |
| know | IngredientCropPestRegistration | Knowledge Base |
| know | InputPriceList | Knowledge Base |
| know | MarketPriceReference | Knowledge Base |
| water | WeatherObservation | Water Management |
| water | SoilMoistureReading | Water Management |
| water | PlotWaterThreshold | Water Management |
| water | IrrigationDeficitLog | Water Management |

**Total tables: 50**

---

## 13. Creation Order

Tables must be created in this order to satisfy foreign key dependencies:

1. `ref.User` *(self-referencing audit FKs deferred)*
2. `ref.Role`, `ref.Action`, `ref.SoilType`, `ref.State`
3. `ref.RoleAction`, `ref.UserRole`, `ref.StateTransition`
4. `cfg.LocalisedText`, `cfg.SystemConfig`
5. `audit.AuditLog`, `audit.StateTransitionLog`
6. `core.Farmer`, `core.Farm`
7. `core.Field`, `core.FieldWaterSource`, `core.FieldSecurityRisk`, `core.FieldSecurityMitigation`
8. `core.Plot`, `core.PlotRiskFactor`, `core.SoilAnalysis`
9. `core.Crop`, `core.Equipment`
10. `know.Blueprint`, `know.BlueprintGrowthStage`, `know.BlueprintCWRSchedule`
11. `know.BlueprintActivity`, `know.BlueprintInputSchedule`, `know.BlueprintPestMonitorSchedule`, `know.BlueprintModerator`
12. `know.AgrochemicalIngredient`, `know.AgrochemicalBrand`, `know.IngredientCropPestRegistration`
13. `know.InputPriceList`, `know.MarketPriceReference`
14. `core.CropPlan`, `core.PlotAllocation`
15. `core.CropPlanActivity`, `core.PestDiseaseObservation`, `core.ChemicalApplication`
16. `core.HarvestEvent`, `core.SalesTransaction`
17. `core.FarmWorker`, `core.FarmWorkerRole`
18. `core.Job`, `core.JobWorkerAssignment`, `core.JobEvidenceRecord`
19. `water.WeatherObservation`, `water.SoilMoistureReading`, `water.PlotWaterThreshold`, `water.IrrigationDeficitLog`

---

*End of Database Schema v0.1*  
*Commit message: `docs: design v0.1 — database schema, 50 tables, SQL Server, six schemas`*
