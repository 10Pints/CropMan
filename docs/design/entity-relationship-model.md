# CropMan — Entity-Relationship Model
**Version:** 0.1  
**Date:** 2026-04-01  
**Author:** Terry (Project Owner)  
**Status:** Draft — Under Review  
**Repository:** CropMan  
**Document Path:** /docs/design/entity-relationship-model.md  

---

## Document Control

| Version | Date | Author | Changes |
|---|---|---|---|
| 0.1 | 2026-04-01 | Terry | Initial ER model derived from Requirements Specification v1.0 |

---

## 1. Overview

This document defines the Entity-Relationship model for CropMan. It is derived directly from the Domain Entity Definitions (DE01–DE25) and requirements in the Requirements Specification v1.0.

**Design decisions agreed prior to this document:**

| Decision | Choice | Rationale |
|---|---|---|
| Audit log pattern | Single `AuditLog` table, one row per change | Satisfies R11.04 in one place; immutable; queryable across all entities |
| Multilingual text | Single `LocalisedText` table (concept_key, language_code, text) | No schema change for new languages; concept_key stable across text edits |
| Soft delete | `deleted_at DATETIME NULL` on all entities | NULL = active; timestamp records when and implies who (via audit log) |
| State machine | Configuration tables: `State`, `StateTransition`, `StateTransitionLog` | Satisfies R12.01.02 — not hardcoded |
| Primary keys | Surrogate integer identity PKs on all tables | Stable, compact FKs; natural keys used as unique constraints |
| Audit columns | `created_by`, `created_at`, `modified_by`, `modified_at` on all tables | Baseline traceability; AuditLog holds the full change history |

---

## 2. Entity Groups

Entities are grouped by domain for clarity. All entities share the standard audit columns defined in section 3.

### Group A — Organisation and Land

```
Farmer ──< Farm ──< Field ──< Plot
```

### Group B — Agronomy Knowledge

```
Crop ──< Blueprint ──< BlueprintActivity
                   ──< BlueprintInputSchedule
                   ──< BlueprintCWRSchedule
                   ──< BlueprintPestMonitorSchedule
Blueprint >──< Moderator (via BlueprintModerator)
Blueprint ──< BlueprintVersion
```

### Group C — Operational Planning

```
Blueprint + Plot + Parameters = CropPlan
CropPlan ──< PlotAllocation ──> Plot
CropPlan ──< CropPlanActivity
CropPlan ──< PestDiseaseObservation
CropPlan ──< ChemicalApplication
CropPlan ──< HarvestEvent
CropPlan ──< SalesTransaction
```

### Group D — Job Queue and Workflow

```
CropPlan ──< Job >── FarmWorker
Job ──< JobEvidenceRecord
FarmWorker >──< Role (via FarmWorkerRole)
```

### Group E — Water Management

```
Plot ──< SoilMoistureReading
Field ──< FieldWaterSource
Farm ──< WeatherObservation
CropPlan ──< IrrigationDeficitLog
```

### Group F — Reference and Configuration

```
LocalisedText
AuditLog
State
StateTransition
StateTransitionLog
Role
Action
RoleAction
SystemConfig
AgrochemicalIngredient ──< AgrochemicalBrand
AgrochemicalIngredient ──< IngredientCropPestRegistration
InputPriceList
MarketPriceReference
```

### Group G — Access Control

```
User >──< Role (via UserRole)
User ──< FarmWorker (optional link)
```

---

## 3. Standard Columns (All Tables)

Every table in the CropMan database includes the following columns. They are not repeated in individual table definitions below.

| Column | Type | Description |
|---|---|---|
| created_by | INT NOT NULL | FK → User.user_id |
| created_at | DATETIME NOT NULL | UTC timestamp of record creation |
| modified_by | INT NOT NULL | FK → User.user_id |
| modified_at | DATETIME NOT NULL | UTC timestamp of last modification |
| deleted_at | DATETIME NULL | NULL = active record. Non-null = soft-deleted |

---

## 4. Entity Definitions

### 4.1 Group A — Organisation and Land

---

#### Farmer
Represents a registered farm owner or grower.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| farmer_id | INT | PK, IDENTITY | |
| user_id | INT | FK → User, UNIQUE | One-to-one with User |
| full_name | NVARCHAR(200) | NOT NULL | |
| contact_phone | NVARCHAR(50) | NULL | |
| contact_email | NVARCHAR(200) | NULL | |
| preferred_language_code | CHAR(10) | NOT NULL | FK → LocalisedText language_code |

**Relationships:**
- 1 Farmer → many Farm

---

#### Farm
A named land holding belonging to a Farmer.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| farm_id | INT | PK, IDENTITY | |
| farmer_id | INT | FK → Farmer, NOT NULL | |
| farm_code | VARCHAR(10) | NOT NULL, UNIQUE | Alphanumeric, starts with letter. e.g. B, M |
| farm_name | NVARCHAR(200) | NOT NULL | |
| plus_code | VARCHAR(20) | NOT NULL | Google Plus Code |
| latitude | DECIMAL(10,7) | NOT NULL | Derived from Plus Code |
| longitude | DECIMAL(10,7) | NOT NULL | Derived from Plus Code |
| elevation_m | INT | NOT NULL | Metres above sea level |
| soil_description | NVARCHAR(500) | NULL | General farm-level soil notes |

**Relationships:**
- 1 Farm → many Field
- Many Farm → 1 Farmer

---

#### Field
A bounded area within a Farm grouping related Plots.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| field_id | INT | PK, IDENTITY | |
| farm_id | INT | FK → Farm, NOT NULL | |
| field_code | VARCHAR(10) | NOT NULL | Alphanumeric, starts with letter. e.g. F1, F2 |
| field_name | NVARCHAR(200) | NOT NULL | Descriptive name e.g. "Lower Slope", "Riverside" |
| full_field_code | VARCHAR(20) | NOT NULL, UNIQUE | Computed: FarmCode.FieldCode e.g. B.F1 |
| plus_code | VARCHAR(20) | NULL | Google Plus Code centrepoint |
| latitude | DECIMAL(10,7) | NULL | |
| longitude | DECIMAL(10,7) | NULL | |
| boundary_geojson | NVARCHAR(MAX) | NULL | GeoJSON polygon |
| area_sqm | INT | NOT NULL | Area in square metres |
| elevation_m | INT | NULL | Metres above sea level |
| soil_type_id | INT | FK → SoilType, NULL | |
| vehicle_access_code | VARCHAR(20) | NOT NULL | Full / LightVehicle / FootOnly / NoAccess |
| rainfall_effectiveness_pct | TINYINT | NOT NULL, DEFAULT 80 | 0–100. Used in CWR calculations |

**Relationships:**
- 1 Field → many Plot
- 1 Field → many FieldWaterSource
- 1 Field → many FieldSecurityRisk
- Many Field → 1 Farm

---

#### FieldWaterSource
Records one or more water sources available to a Field.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| field_water_source_id | INT | PK, IDENTITY | |
| field_id | INT | FK → Field, NOT NULL | |
| water_source_code | VARCHAR(20) | NOT NULL | None / River / Tap / Carried |
| notes | NVARCHAR(500) | NULL | e.g. "IBC totes, bowser access" |
| is_primary | BIT | NOT NULL, DEFAULT 0 | Marks the primary source |

---

#### FieldSecurityRisk
Records security threats and mitigations at Field level.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| field_security_risk_id | INT | PK, IDENTITY | |
| field_id | INT | FK → Field, NOT NULL | |
| risk_type_code | VARCHAR(30) | NOT NULL | CropTheft / EquipmentTheft / NPA / Wildlife / Other |
| severity_code | VARCHAR(10) | NOT NULL | Low / Medium / High |
| description | NVARCHAR(500) | NULL | |
| date_first_recorded | DATE | NOT NULL | |
| resolved_at | DATETIME | NULL | NULL = active risk |

---

#### FieldSecurityMitigation
Records active mitigations in place for a Field.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| field_security_mitigation_id | INT | PK, IDENTITY | |
| field_id | INT | FK → Field, NOT NULL | |
| mitigation_type_code | VARCHAR(30) | NOT NULL | OnSiteResidence / Fencing / Lighting / Guard / Other |
| description | NVARCHAR(500) | NULL | |
| date_implemented | DATE | NOT NULL | |
| responsible_person | NVARCHAR(200) | NULL | |

---

#### Plot
The atomic unit of agronomic activity. Belongs to a Field.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| plot_id | INT | PK, IDENTITY | |
| field_id | INT | FK → Field, NOT NULL | |
| farm_id | INT | FK → Farm, NOT NULL | Denormalised for query convenience |
| plot_number | INT | NOT NULL | Numeric only |
| full_plot_code | VARCHAR(30) | NOT NULL, UNIQUE | Computed: FarmCode.FieldCode.PlotNumber e.g. B.F1.3 |
| plus_code | VARCHAR(20) | NULL | Google Plus Code centrepoint |
| latitude | DECIMAL(10,7) | NULL | |
| longitude | DECIMAL(10,7) | NULL | |
| boundary_geojson | NVARCHAR(MAX) | NULL | GeoJSON polygon |
| area_sqm | INT | NOT NULL | Square metres, whole integer |
| elevation_m | INT | NULL | Metres above sea level |
| slope_code | VARCHAR(20) | NOT NULL | Flat / Gentle / Moderate / Steep / VerySteep |
| aspect_direction | VARCHAR(10) | NULL | Compass direction of downslope face |
| soil_type_id | INT | FK → SoilType, NULL | Overrides field-level if set |
| water_access_override_code | VARCHAR(20) | NULL | NULL = inherits Field water source |
| current_state_id | INT | FK → State, NOT NULL | Plot state machine |

**Relationships:**
- 1 Plot → many PlotAllocation
- 1 Plot → many PlotRiskFactor
- 1 Plot → many SoilAnalysis
- 1 Plot → many SoilMoistureReading

**Constraint:** `full_plot_code` is immutable once Crop Plan history exists (enforced via stored procedure).

---

#### PlotRiskFactor
Recorded biological, environmental, or physical risk factors for a Plot.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| plot_risk_factor_id | INT | PK, IDENTITY | |
| plot_id | INT | FK → Plot, NOT NULL | |
| risk_type_code | VARCHAR(30) | NOT NULL | PestPressure / DiseasePressure / WindExposure / FloodingRisk / ErosionRisk / DroughtRisk / TopographicalHazard |
| severity_rating | TINYINT | NOT NULL | 1–5 (1 = lowest risk) |
| description | NVARCHAR(500) | NULL | |
| date_first_recorded | DATE | NOT NULL | |
| resolved_at | DATETIME | NULL | NULL = active risk |
| recorded_by | INT | FK → User, NOT NULL | |

---

#### SoilAnalysis
Timestamped soil analysis results per Plot.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| soil_analysis_id | INT | PK, IDENTITY | |
| plot_id | INT | FK → Plot, NOT NULL | |
| analysis_date | DATE | NOT NULL | |
| ph | DECIMAL(4,2) | NULL | |
| nitrogen_pct | DECIMAL(5,3) | NULL | |
| phosphorus_ppm | DECIMAL(8,3) | NULL | |
| potassium_ppm | DECIMAL(8,3) | NULL | |
| organic_matter_pct | DECIMAL(5,3) | NULL | |
| notes | NVARCHAR(500) | NULL | |
| recorded_by | INT | FK → User, NOT NULL | |

---

#### SoilType
Reference table for standard soil classifications.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| soil_type_id | INT | PK, IDENTITY | |
| soil_type_code | VARCHAR(30) | NOT NULL, UNIQUE | e.g. SandyLoam, ClayLoam, LateraticClay |
| description_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |

---

### 4.2 Group B — Agronomy Knowledge

---

#### Crop
Master list of crop types.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| crop_id | INT | PK, IDENTITY | |
| common_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| scientific_name | NVARCHAR(200) | NULL | |
| crop_category_code | VARCHAR(30) | NOT NULL | e.g. Fruit / Vegetable / RootCrop / Legume / Cereal |
| typical_growth_days | INT | NULL | Indicative only |
| agronomic_notes_key | VARCHAR(100) | NULL | FK → LocalisedText concept_key |

---

#### Blueprint
Reusable agronomic knowledge template for a crop.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_id | INT | PK, IDENTITY | |
| crop_id | INT | FK → Crop, NOT NULL | |
| blueprint_name | NVARCHAR(200) | NOT NULL | |
| version_number | INT | NOT NULL, DEFAULT 1 | Increments on each new version |
| parent_blueprint_id | INT | FK → Blueprint, NULL | Points to previous version |
| lifecycle_state_id | INT | FK → State, NOT NULL | Blueprint state machine |
| agronomic_approach_code | VARCHAR(30) | NOT NULL | Conventional / LowInput / Regenerative / Other |
| target_conditions | NVARCHAR(500) | NULL | Growing conditions this blueprint is designed for |
| expected_yield_min_kg_per_sqm | DECIMAL(10,4) | NULL | |
| expected_yield_max_kg_per_sqm | DECIMAL(10,4) | NULL | |
| is_seed_blueprint | BIT | NOT NULL, DEFAULT 0 | True = pre-populated Seed Knowledge Base entry |
| pending_field_validation | BIT | NOT NULL, DEFAULT 1 | True until approved post crop cycle |

**Relationships:**
- 1 Blueprint → many BlueprintActivity
- 1 Blueprint → many BlueprintInputSchedule
- 1 Blueprint → many BlueprintCWRSchedule
- 1 Blueprint → many BlueprintPestMonitorSchedule
- 1 Blueprint → many BlueprintGrowthStage
- Many Blueprint → many Moderator (via BlueprintModerator)

---

#### BlueprintGrowthStage
Defines the named growth stages for a Blueprint and their relative timing.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| growth_stage_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| stage_code | VARCHAR(30) | NOT NULL | Seedling / Vegetative / Flowering / Fruiting / Maturation |
| stage_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| start_day_from_planting | INT | NOT NULL | Relative day from planting |
| end_day_from_planting | INT | NOT NULL | |
| sequence_order | INT | NOT NULL | Display order |

---

#### BlueprintCWRSchedule
Crop Water Requirement per growth stage per Blueprint.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_cwr_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| growth_stage_id | INT | FK → BlueprintGrowthStage, NOT NULL | |
| cwr_mm_per_day | DECIMAL(6,2) | NOT NULL | Stored in mm/day = L/m²/day |

---

#### BlueprintActivity
Scheduled activities within a Blueprint, expressed in relative days from planting.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_activity_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| activity_type_code | VARCHAR(30) | NOT NULL | e.g. Planting / Fertilise / Spray / Irrigate / Monitor / Harvest |
| name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| day_from_planting | INT | NOT NULL | Relative schedule offset |
| duration_hours | DECIMAL(5,2) | NULL | Estimated duration |
| required_role_id | INT | FK → Role, NOT NULL | Role required to execute this activity |
| is_conditional | BIT | NOT NULL, DEFAULT 0 | True = triggered by condition, not fixed schedule |
| condition_description | NVARCHAR(500) | NULL | Human-readable condition trigger |
| notes_key | VARCHAR(100) | NULL | FK → LocalisedText concept_key |
| requires_photo_evidence | BIT | NOT NULL, DEFAULT 0 | Drives Job photo evidence policy |

---

#### BlueprintInputSchedule
Agronomic inputs (fertilisers, chemicals, etc.) scheduled in a Blueprint.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_input_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| blueprint_activity_id | INT | FK → BlueprintActivity, NULL | Associated activity if applicable |
| input_type_code | VARCHAR(30) | NOT NULL | Fertiliser / Chemical / Seed / Other |
| input_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| application_rate_per_sqm | DECIMAL(10,4) | NULL | Standard rate per m² |
| unit_code | VARCHAR(20) | NOT NULL | g / kg / ml / L |
| day_from_planting | INT | NOT NULL | |

---

#### BlueprintPestMonitorSchedule
Pest and disease monitoring checkpoints in a Blueprint.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_pest_monitor_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| pest_or_disease_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| day_from_planting | INT | NOT NULL | |
| monitoring_notes_key | VARCHAR(100) | NULL | FK → LocalisedText concept_key |

---

#### BlueprintModerator
Junction table: many-to-many between Blueprint and Moderator users.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| blueprint_moderator_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | |
| user_id | INT | FK → User, NOT NULL | Must hold Blueprint Moderator role |
| assigned_at | DATETIME | NOT NULL | |
| assigned_by | INT | FK → User, NOT NULL | |
| action_code | VARCHAR(20) | NULL | Approved / Rejected / RevisionRequested |
| action_at | DATETIME | NULL | |
| action_notes | NVARCHAR(500) | NULL | |

---

### 4.3 Group C — Operational Planning

---

#### CropPlan
A Blueprint instantiated against one or more Plots for a specific period.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| crop_plan_id | INT | PK, IDENTITY | |
| blueprint_id | INT | FK → Blueprint, NOT NULL | Must be Active Blueprint |
| farm_id | INT | FK → Farm, NOT NULL | Denormalised for query convenience |
| plan_name | NVARCHAR(200) | NOT NULL | |
| planned_start_date | DATE | NOT NULL | |
| target_harvest_date | DATE | NOT NULL | |
| current_state_id | INT | FK → State, NOT NULL | Crop Plan state machine |
| nominal_profitability_php | DECIMAL(14,2) | NULL | Calculated at creation |
| cancellation_reason | NVARCHAR(500) | NULL | Mandatory if state = Cancelled |

**Relationships:**
- 1 CropPlan → many PlotAllocation
- 1 CropPlan → many CropPlanActivity
- 1 CropPlan → many HarvestEvent
- 1 CropPlan → many SalesTransaction
- 1 CropPlan → many Job
- 1 CropPlan → many IrrigationDeficitLog

---

#### PlotAllocation
Junction entity: assigns a Plot (or portion) to a CropPlan for a period.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| plot_allocation_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| plot_id | INT | FK → Plot, NOT NULL | |
| allocated_area_sqm | INT | NULL | NULL = full plot |
| allocated_pct | TINYINT | NULL | 0–100. Alternative to area |
| start_date | DATE | NOT NULL | |
| expected_end_date | DATE | NOT NULL | |

---

#### CropPlanActivity
Planned and unplanned activities recorded against a CropPlan.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| crop_plan_activity_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| plot_id | INT | FK → Plot, NULL | Specific plot if applicable |
| blueprint_activity_id | INT | FK → BlueprintActivity, NULL | NULL = unplanned intervention |
| activity_type_code | VARCHAR(30) | NOT NULL | |
| activity_date | DATE | NOT NULL | |
| is_planned | BIT | NOT NULL | True = from Blueprint schedule |
| operator_user_id | INT | FK → User, NULL | |
| notes | NVARCHAR(1000) | NULL | |

**Relationships:**
- 1 CropPlanActivity → many ChemicalApplication (where type = Spray)

---

#### PestDiseaseObservation
Recorded pest or disease sightings against a Plot.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| observation_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| plot_id | INT | FK → Plot, NOT NULL | |
| observation_date | DATE | NOT NULL | |
| pest_or_disease_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| severity_rating | TINYINT | NOT NULL | 1–5 |
| affected_area_sqm | INT | NULL | |
| recorded_by | INT | FK → User, NOT NULL | |
| tds_query_raised | BIT | NOT NULL, DEFAULT 0 | True = linked to Treatment Decision Support query |
| risk_profile_update_flagged | BIT | NOT NULL, DEFAULT 0 | True = system flagged for PlotRiskFactor review |
| notes | NVARCHAR(1000) | NULL | |

---

#### ChemicalApplication
Records a chemical spray event against a CropPlan activity.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| chemical_application_id | INT | PK, IDENTITY | |
| crop_plan_activity_id | INT | FK → CropPlanActivity, NOT NULL | |
| plot_id | INT | FK → Plot, NOT NULL | |
| ingredient_id | INT | FK → AgrochemicalIngredient, NOT NULL | |
| brand_id | INT | FK → AgrochemicalBrand, NULL | |
| application_date | DATE | NOT NULL | |
| application_rate_per_sqm | DECIMAL(10,4) | NOT NULL | |
| volume_prepared_litres | DECIMAL(8,2) | NULL | |
| area_treated_sqm | INT | NOT NULL | |
| operator_user_id | INT | FK → User, NOT NULL | |
| phi_end_date | DATE | NOT NULL | Calculated: application_date + PHI days |
| phi_conflict_flagged | BIT | NOT NULL, DEFAULT 0 | True = PHI end date after harvest date |

---

#### HarvestEvent
Records a harvest against a CropPlan.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| harvest_event_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| plot_id | INT | FK → Plot, NOT NULL | |
| harvest_date | DATE | NOT NULL | |
| quantity_kg | DECIMAL(10,3) | NOT NULL | |
| quality_grade | TINYINT | NOT NULL | 1 (premium) – 5 (reject) |
| recorded_by | INT | FK → User, NOT NULL | |
| yield_out_of_range | BIT | NOT NULL, DEFAULT 0 | True = flagged by validation |
| yield_explanation | NVARCHAR(500) | NULL | Required if yield_out_of_range = true |
| notes | NVARCHAR(500) | NULL | |

---

#### SalesTransaction
Records a produce sale against a CropPlan.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| sales_transaction_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| transaction_date | DATE | NOT NULL | |
| buyer_name | NVARCHAR(200) | NOT NULL | |
| quantity_kg | DECIMAL(10,3) | NOT NULL | |
| unit_price_php | DECIMAL(10,2) | NOT NULL | |
| total_value_php | DECIMAL(14,2) | NOT NULL | Calculated: quantity × unit_price |
| recorded_by | INT | FK → User, NOT NULL | |
| notes | NVARCHAR(500) | NULL | |

---

#### Equipment
Farm equipment records.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| equipment_id | INT | PK, IDENTITY | |
| farm_id | INT | FK → Farm, NOT NULL | |
| equipment_name | NVARCHAR(200) | NOT NULL | |
| equipment_type_code | VARCHAR(30) | NOT NULL | e.g. Sprayer / MobileChickenPen / Tractor |
| operational_status_code | VARCHAR(20) | NOT NULL | Operational / Downtime / Maintenance |
| downtime_reason | NVARCHAR(500) | NULL | Required if status = Downtime |

---

### 4.4 Group D — Job Queue and Workflow

---

#### Job
A discrete, assignable unit of farm work.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| job_id | INT | PK, IDENTITY | |
| job_reference | VARCHAR(30) | NOT NULL, UNIQUE | Human-readable reference e.g. JOB-2026-00001 |
| crop_plan_id | INT | FK → CropPlan, NULL | NULL = ad hoc job not tied to a plan |
| farm_id | INT | FK → Farm, NOT NULL | |
| field_id | INT | FK → Field, NULL | |
| plot_id | INT | FK → Plot, NULL | |
| blueprint_activity_id | INT | FK → BlueprintActivity, NULL | Source activity if generated from Blueprint |
| job_type_code | VARCHAR(30) | NOT NULL | Mirrors activity_type_code |
| description | NVARCHAR(500) | NOT NULL | |
| required_role_id | INT | FK → Role, NOT NULL | |
| scheduled_date | DATE | NOT NULL | |
| priority_code | VARCHAR(10) | NOT NULL, DEFAULT 'Normal' | Low / Normal / High / Urgent |
| current_state_id | INT | FK → State, NOT NULL | Job state machine |
| assigned_worker_id | INT | FK → FarmWorker, NULL | |
| assigned_at | DATETIME | NULL | |
| completed_at | DATETIME | NULL | |
| actual_duration_hours | DECIMAL(5,2) | NULL | |
| requires_photo_evidence | BIT | NOT NULL, DEFAULT 0 | Configurable per job type |
| generation_source_code | VARCHAR(20) | NOT NULL | Blueprint / StateTransition / Alert / Manual |
| rejection_reason | NVARCHAR(500) | NULL | Required on rejection |
| predecessor_job_id | INT | FK → Job, NULL | Self-referencing for dependency chain |

**Relationships:**
- 1 Job → many JobEvidenceRecord
- 1 Job → many JobWorkerAssignment (for multi-worker jobs)

---

#### JobWorkerAssignment
Supports assignment of multiple workers to a single Job.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| job_worker_assignment_id | INT | PK, IDENTITY | |
| job_id | INT | FK → Job, NOT NULL | |
| farm_worker_id | INT | FK → FarmWorker, NOT NULL | |
| assigned_at | DATETIME | NOT NULL | |
| assigned_by | INT | FK → User, NOT NULL | |

---

#### JobEvidenceRecord
Photographic evidence attached to a Job.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| job_evidence_id | INT | PK, IDENTITY | |
| job_id | INT | FK → Job, NOT NULL | |
| stage_code | VARCHAR(10) | NOT NULL | Before / During / After |
| image_storage_path | NVARCHAR(500) | NOT NULL | Path or blob storage reference |
| capture_timestamp | DATETIME | NOT NULL | |
| gps_latitude | DECIMAL(10,7) | NULL | |
| gps_longitude | DECIMAL(10,7) | NULL | |
| submitted_by_user_id | INT | FK → User, NOT NULL | May be Dispatcher acting on behalf |
| source_type_code | VARCHAR(20) | NOT NULL, DEFAULT 'InApp' | InApp / WhatsApp / SMS (future) |
| notes | NVARCHAR(500) | NULL | |

---

#### FarmWorker
A person who executes Jobs. May or may not have a system User account.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| farm_worker_id | INT | PK, IDENTITY | |
| user_id | INT | FK → User, NULL, UNIQUE | NULL if no system account |
| farm_id | INT | FK → Farm, NOT NULL | Primary farm |
| worker_name | NVARCHAR(200) | NOT NULL | |
| employment_type_code | VARCHAR(20) | NOT NULL | Permanent / Casual / Family |
| day_rate_php | DECIMAL(8,2) | NULL | Required for Casual |
| notification_method_code | VARCHAR(20) | NOT NULL, DEFAULT 'InApp' | InApp / SMS / WhatsApp |
| contact_details | NVARCHAR(200) | NULL | Phone number for SMS/WhatsApp |

**Relationships:**
- 1 FarmWorker → many FarmWorkerRole

---

#### FarmWorkerRole
Junction: Farm Worker to Role assignments.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| farm_worker_role_id | INT | PK, IDENTITY | |
| farm_worker_id | INT | FK → FarmWorker, NOT NULL | |
| role_id | INT | FK → Role, NOT NULL | |
| assigned_at | DATETIME | NOT NULL | |
| assigned_by | INT | FK → User, NOT NULL | |

---

### 4.5 Group E — Water Management

---

#### WeatherObservation
Manual weather recording at Farm (or Field/Plot) level.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| weather_observation_id | INT | PK, IDENTITY | |
| farm_id | INT | FK → Farm, NOT NULL | |
| field_id | INT | FK → Field, NULL | NULL = farm-level observation |
| plot_id | INT | FK → Plot, NULL | NULL unless plot-specific |
| observation_date | DATE | NOT NULL | |
| rainfall_mm | DECIMAL(6,2) | NULL | Gross rainfall |
| wind_strength_code | VARCHAR(20) | NULL | Calm / Light / Moderate / Strong / VeryStrong |
| wind_direction | VARCHAR(10) | NULL | Compass direction |
| temperature_c | DECIMAL(5,2) | NULL | Estimated °C |
| notable_event | NVARCHAR(500) | NULL | e.g. "Typhoon signal 1 raised" |
| recorded_by | INT | FK → User, NOT NULL | |

---

#### SoilMoistureReading
Timestamped probe readings at Plot level.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| soil_moisture_reading_id | INT | PK, IDENTITY | |
| plot_id | INT | FK → Plot, NOT NULL | |
| reading_timestamp | DATETIME | NOT NULL | |
| depth_cm | INT | NOT NULL | Probe insertion depth |
| moisture_pct | DECIMAL(5,2) | NOT NULL | Volumetric moisture % |
| source_type_code | VARCHAR(20) | NOT NULL, DEFAULT 'Manual' | Manual / Sensor (future) |
| sensor_id | NVARCHAR(100) | NULL | For future automated sensor integration |
| recorded_by | INT | FK → User, NULL | NULL if automated |

---

#### PlotWaterThreshold
Field capacity and wilting point reference values per Plot.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| plot_water_threshold_id | INT | PK, IDENTITY | |
| plot_id | INT | FK → Plot, NOT NULL, UNIQUE | One set of thresholds per plot |
| field_capacity_pct | DECIMAL(5,2) | NULL | Moisture % at field capacity |
| wilting_point_pct | DECIMAL(5,2) | NULL | Permanent wilting point |
| notes | NVARCHAR(500) | NULL | |

---

#### IrrigationDeficitLog
Calculated irrigation deficit snapshots per CropPlan per Plot.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| irrigation_deficit_log_id | INT | PK, IDENTITY | |
| crop_plan_id | INT | FK → CropPlan, NOT NULL | |
| plot_id | INT | FK → Plot, NOT NULL | |
| calculation_date | DATE | NOT NULL | |
| cumulative_cwr_mm | DECIMAL(10,2) | NOT NULL | CWR to date |
| cumulative_effective_rainfall_mm | DECIMAL(10,2) | NOT NULL | |
| soil_moisture_buffer_mm | DECIMAL(10,2) | NULL | Derived from latest probe reading |
| deficit_mm | DECIMAL(10,2) | NOT NULL | CWR − rainfall − buffer |
| crop_vigour_score | TINYINT | NULL | 1–5 operator assessment |
| irrigation_job_generated | BIT | NOT NULL, DEFAULT 0 | True if Job triggered |
| recommended_volume_litres | DECIMAL(10,2) | NULL | deficit_mm × plot_area_sqm |
| calculated_by | INT | FK → User, NOT NULL | |

---

### 4.6 Group F — Reference and Configuration

---

#### LocalisedText
All user-facing text stored here, keyed by concept and language.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| localised_text_id | INT | PK, IDENTITY | |
| concept_key | VARCHAR(100) | NOT NULL | Stable identifier e.g. "crop.papaya.name" |
| language_code | CHAR(10) | NOT NULL | e.g. en, ceb, tl |
| text_value | NVARCHAR(1000) | NOT NULL | |

**Unique constraint:** (concept_key, language_code)

---

#### AuditLog
Immutable record of all data-modifying actions across all entities.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| audit_log_id | BIGINT | PK, IDENTITY | BIGINT — high volume expected |
| table_name | VARCHAR(100) | NOT NULL | Target table |
| record_id | INT | NOT NULL | PK of affected record |
| action_code | VARCHAR(10) | NOT NULL | INSERT / UPDATE / DELETE |
| user_id | INT | NOT NULL | FK → User |
| role_ids_at_time | NVARCHAR(200) | NOT NULL | JSON array of role IDs active at time of action |
| action_timestamp | DATETIME | NOT NULL | UTC |
| column_name | VARCHAR(100) | NULL | NULL for INSERT/DELETE |
| previous_value | NVARCHAR(MAX) | NULL | |
| new_value | NVARCHAR(MAX) | NULL | |

**Constraint:** No UPDATE or DELETE operations permitted on AuditLog (enforced via stored procedure and DB permission). INSERT only.

---

#### State
All valid states for all state-machined objects.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| state_id | INT | PK, IDENTITY | |
| object_type_code | VARCHAR(30) | NOT NULL | Plot / CropPlan / Blueprint / Job |
| state_code | VARCHAR(30) | NOT NULL | e.g. Growing, Active, Verified |
| state_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| is_terminal | BIT | NOT NULL, DEFAULT 0 | True = no further transitions out |

**Unique constraint:** (object_type_code, state_code)

---

#### StateTransition
Valid transitions between states, with required role.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| state_transition_id | INT | PK, IDENTITY | |
| object_type_code | VARCHAR(30) | NOT NULL | |
| from_state_id | INT | FK → State, NOT NULL | |
| to_state_id | INT | FK → State, NOT NULL | |
| required_role_id | INT | FK → Role, NULL | NULL = any authenticated user |
| operation_name | VARCHAR(100) | NOT NULL | Human-readable e.g. "Mark as Growing" |
| can_be_automated | BIT | NOT NULL, DEFAULT 0 | True = system may trigger |

---

#### StateTransitionLog
Immutable record of every state change.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| state_transition_log_id | BIGINT | PK, IDENTITY | |
| object_type_code | VARCHAR(30) | NOT NULL | |
| record_id | INT | NOT NULL | PK of the transitioned object |
| state_transition_id | INT | FK → StateTransition, NOT NULL | |
| from_state_id | INT | FK → State, NOT NULL | |
| to_state_id | INT | FK → State, NOT NULL | |
| triggered_by_user_id | INT | FK → User, NULL | NULL if automated |
| triggered_at | DATETIME | NOT NULL | |
| trigger_source_code | VARCHAR(20) | NOT NULL | Manual / System / JobCompletion |
| notes | NVARCHAR(500) | NULL | |

---

#### Role
System roles.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| role_id | INT | PK, IDENTITY | |
| role_code | VARCHAR(50) | NOT NULL, UNIQUE | e.g. SystemAdministrator, Harvester |
| role_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |

---

#### Action
All system actions that can be permission-controlled.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| action_id | INT | PK, IDENTITY | |
| action_code | VARCHAR(100) | NOT NULL, UNIQUE | e.g. CropPlan.Create, Job.Verify |
| action_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| description_key | VARCHAR(100) | NULL | FK → LocalisedText concept_key |

---

#### RoleAction
Junction: which Actions are permitted for each Role.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| role_action_id | INT | PK, IDENTITY | |
| role_id | INT | FK → Role, NOT NULL | |
| action_id | INT | FK → Action, NOT NULL | |

**Unique constraint:** (role_id, action_id)

---

#### User
System user accounts.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| user_id | INT | PK, IDENTITY | |
| username | NVARCHAR(100) | NOT NULL, UNIQUE | Login identifier |
| email | NVARCHAR(200) | NOT NULL, UNIQUE | |
| password_hash | NVARCHAR(500) | NOT NULL | Hashed — never plain text |
| preferred_language_code | CHAR(10) | NOT NULL, DEFAULT 'en' | |
| last_login_at | DATETIME | NULL | |
| data_quality_score | DECIMAL(5,2) | NULL | Calculated score 0–100 |
| is_blueprint_moderator | BIT | NOT NULL, DEFAULT 0 | |

**Relationships:**
- 1 User → many UserRole

---

#### UserRole
Junction: User to Role assignments.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| user_role_id | INT | PK, IDENTITY | |
| user_id | INT | FK → User, NOT NULL | |
| role_id | INT | FK → Role, NOT NULL | |
| assigned_at | DATETIME | NOT NULL | |
| assigned_by | INT | FK → User, NOT NULL | |

**Unique constraint:** (user_id, role_id)

---

#### AgrochemicalIngredient
Registered active ingredients in the LRAP knowledge base.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| ingredient_id | INT | PK, IDENTITY | |
| ingredient_name | NVARCHAR(200) | NOT NULL | |
| mode_of_action | NVARCHAR(200) | NULL | e.g. "FRAC Group 11 — QoI" |
| mode_of_action_code | VARCHAR(30) | NULL | Standardised code for resistance grouping |
| resistance_threshold | TINYINT | NULL | Applications per season before warning |
| data_source | NVARCHAR(200) | NOT NULL | e.g. "LRAP 2022" |
| data_version_date | DATE | NOT NULL | |
| last_reviewed_date | DATE | NULL | |
| has_data_gaps | BIT | NOT NULL, DEFAULT 0 | |
| data_gap_notes | NVARCHAR(500) | NULL | |

---

#### AgrochemicalBrand
Commercial products containing a registered active ingredient.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| brand_id | INT | PK, IDENTITY | |
| ingredient_id | INT | FK → AgrochemicalIngredient, NOT NULL | |
| brand_name | NVARCHAR(200) | NOT NULL | |
| manufacturer | NVARCHAR(200) | NULL | |
| formulation_type | NVARCHAR(100) | NULL | e.g. EC, WP, SC |

---

#### IngredientCropPestRegistration
Registered crop + pest/disease combinations per ingredient.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| registration_id | INT | PK, IDENTITY | |
| ingredient_id | INT | FK → AgrochemicalIngredient, NOT NULL | |
| crop_id | INT | FK → Crop, NOT NULL | |
| pest_or_disease_name | NVARCHAR(200) | NOT NULL | |
| application_rate_min | DECIMAL(10,4) | NULL | |
| application_rate_max | DECIMAL(10,4) | NULL | |
| application_rate_unit | VARCHAR(20) | NULL | e.g. ml/L, g/ha |
| application_method | NVARCHAR(200) | NULL | |
| phi_days | INT | NULL | Pre-harvest interval |
| rei_hours | INT | NULL | Re-entry interval |

---

#### InputPriceList
Standard unit prices for agronomic inputs.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| input_price_id | INT | PK, IDENTITY | |
| input_type_code | VARCHAR(30) | NOT NULL | Fertiliser / Chemical / Seed / Labour / Other |
| input_name_key | VARCHAR(100) | NOT NULL | FK → LocalisedText concept_key |
| unit_code | VARCHAR(20) | NOT NULL | kg / L / bag / day |
| unit_price_php | DECIMAL(10,2) | NOT NULL | |
| effective_from | DATE | NOT NULL | |
| effective_to | DATE | NULL | NULL = current price |

---

#### MarketPriceReference
Typical farm-gate prices per crop.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| market_price_id | INT | PK, IDENTITY | |
| crop_id | INT | FK → Crop, NOT NULL | |
| price_per_kg_php | DECIMAL(10,2) | NOT NULL | |
| effective_from | DATE | NOT NULL | |
| effective_to | DATE | NULL | NULL = current price |
| notes | NVARCHAR(200) | NULL | |

---

#### SystemConfig
Key-value store for all configurable system parameters.

| Column | Type | Constraints | Notes |
|---|---|---|---|
| config_id | INT | PK, IDENTITY | |
| config_key | VARCHAR(100) | NOT NULL, UNIQUE | e.g. JobGenerationLeadDays, IrrigationDeficitThresholdMm |
| config_value | NVARCHAR(500) | NOT NULL | |
| description_key | VARCHAR(100) | NULL | FK → LocalisedText concept_key |
| last_updated_by | INT | FK → User, NOT NULL | |

**Phase 1 seed values:**

| config_key | Default Value | Requirement |
|---|---|---|
| JobGenerationLeadDays | 7 | R13.01.01 |
| IrrigationDeficitThresholdMm | 20 | R14.04.03 |
| DefaultRainfallEffectivenessPct | 80 | R14.02.02 |
| QualityGradeScale | 1-5 | R05.02 |

---

## 5. Relationship Summary

| Relationship | Cardinality | Notes |
|---|---|---|
| Farmer → Farm | 1:M | A farmer may own multiple farms |
| Farm → Field | 1:M | A farm has one or more fields |
| Field → Plot | 1:M | A field has one or more plots |
| Field → FieldWaterSource | 1:M | Multiple water sources per field |
| Field → FieldSecurityRisk | 1:M | Multiple risks per field |
| Plot → PlotAllocation | 1:M | A plot may be allocated to many plans |
| CropPlan → PlotAllocation | 1:M | A plan may span multiple plots |
| Blueprint → CropPlan | 1:M | A blueprint may generate many plans |
| Blueprint → BlueprintModerator | M:M | Via BlueprintModerator junction |
| User → UserRole | M:M | Via UserRole junction |
| Role → RoleAction | M:M | Via RoleAction junction |
| FarmWorker → FarmWorkerRole | M:M | Via FarmWorkerRole junction |
| Job → JobWorkerAssignment | 1:M | Multiple workers per job |
| Job → JobEvidenceRecord | 1:M | Multiple photos per job |
| Job → Job | self-ref | predecessor_job_id for dependency chain |
| AgrochemicalIngredient → AgrochemicalBrand | 1:M | Many brands per ingredient |
| AgrochemicalIngredient → IngredientCropPestRegistration | 1:M | |
| Plot → SoilMoistureReading | 1:M | Time-series readings |
| CropPlan → IrrigationDeficitLog | 1:M | Calculation snapshots over time |

---

## 6. Phase 2 Extension Points

The following capabilities are deferred to Phase 2. The Phase 1 schema accommodates them without structural change:

| Capability | Phase 1 Provision |
|---|---|
| Automated IoT soil moisture sensors | `source_type_code` on SoilMoistureReading; `sensor_id` column ready |
| 15-day weather forecast API feed | IrrigationDeficitLog accepts forecast rainfall as an additional column (additive) |
| Offline sync | `created_at` / `modified_at` timestamps on all tables support conflict resolution |
| WhatsApp photo submission | `source_type_code` on JobEvidenceRecord already includes 'WhatsApp' |
| Additional languages | LocalisedText: insert new language_code rows only |
| Multi-tenant activation | `farm_id` isolation already in place on all operational tables |

---

## 7. Table Count Summary

| Group | Tables |
|---|---|
| A — Organisation and Land | Farmer, Farm, Field, FieldWaterSource, FieldSecurityRisk, FieldSecurityMitigation, Plot, PlotRiskFactor, SoilAnalysis, SoilType |
| B — Agronomy Knowledge | Crop, Blueprint, BlueprintGrowthStage, BlueprintCWRSchedule, BlueprintActivity, BlueprintInputSchedule, BlueprintPestMonitorSchedule, BlueprintModerator |
| C — Operational Planning | CropPlan, PlotAllocation, CropPlanActivity, PestDiseaseObservation, ChemicalApplication, HarvestEvent, SalesTransaction, Equipment |
| D — Job Queue | Job, JobWorkerAssignment, JobEvidenceRecord, FarmWorker, FarmWorkerRole |
| E — Water Management | WeatherObservation, SoilMoistureReading, PlotWaterThreshold, IrrigationDeficitLog |
| F — Reference and Config | LocalisedText, AuditLog, State, StateTransition, StateTransitionLog, Role, Action, RoleAction, User, UserRole, AgrochemicalIngredient, AgrochemicalBrand, IngredientCropPestRegistration, InputPriceList, MarketPriceReference, SystemConfig |

**Total tables: 46**

---

*End of Entity-Relationship Model v0.1*  
*Commit message: `docs: design v0.1 — entity-relationship model, 46 tables, derived from requirements v1.0`*
