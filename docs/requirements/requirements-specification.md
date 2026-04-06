# CropMan — Requirements Specification
**Version:** 1.1  
**Date:** 2026-04-05  
**Author:** Terry (Project Owner)  
**Status:** Active — Post-baseline amendment  
**Repository:** CropMan  
**Document Path:** /docs/requirements/requirements-specification.md  

---

## Document Control

| Version | Date | Author | Changes |
|---|---|---|---|
| 0.1 | 2026-03-23 | Terry | Initial baseline from elicitation session 1 |
| 0.2 | 2026-03-24 | Terry | RBAC, State Machine, Job Queue, Worker Management, Photo Evidence, OFW Persona, Scope Decisions S07–S08, User Personas UP01–UP04, Domain Entities DE18–DE21, Domains 11–13 |
| 0.3 | 2026-03-31 | Terry | Formalisation pass: heading numbering corrected; R03.03/R07.01 duplication resolved; Status Summary updated; DE cross-references added; language tightened |
| 0.4 | 2026-03-31 | Terry | All open questions OQ01–OQ10 resolved and closed as CD01–CD10 |
| 0.5 | 2026-03-31 | Terry | Farm→Field→Plot hierarchy introduced: DE22 (Field) added; DE03 updated; DE05 (Plot) updated; R01.02 updated; new R01.06 Field master data; new R01.07 Field Security Risk Profile; Plot identifier convention updated to three-part hierarchical code in section 1.6; R01.03.02 updated; R13.02.02 filter updated to include field. DE24 (Crop Water Requirement) and DE25 (Soil Moisture Reading) added. Domain 14 (Water Management) added: R14.01–R14.04. Advanced capabilities (IoT sensor feeds, weather forecast API) deferred to Phase 2 with architecture notes. Quality grade scale corrected: 1 = highest (premium), 5 = lowest (reject) — R05.02.01 and CD04 updated |
| 1.0 | 2026-04-01 | Terry | Baselined. All requirements agreed. No content change from v0.5. Status promoted from Draft to Baselined. Progressing to Analysis and Design. |
| 1.1 | 2026-04-05 | Terry | Domain 15 — Worker Competency and Training added: DE26 (CompetencyType), DE27 (WorkerCompetencyRecord); R15.01–R15.04; Training Officer role added to R11.02; Job allocation competency check added to R13.03; CD14–CD16 closed |

---

## 1. Introduction

### 1.1 Purpose
This document records the agreed functional and non-functional requirements for CropMan — a cross-platform crop management and agronomy planning application. It is a living document. All changes shall be version controlled via Git with descriptive commit messages.

### 1.2 Scope Reference
This document is governed by scope decisions S01–S08 and vision statement V01, recorded in `/docs/decisions/scope-and-vision.md`. All requirements in this document SHALL be consistent with those decisions.

### 1.3 Definition of Quality
Quality is defined as **fitness for purpose**. A requirement is of sufficient quality when it is clear, unambiguous, testable, and traceable to the project vision. No amount of testing can compensate for poorly stated requirements.

### 1.4 Requirements Language Convention
- **SHALL** — mandatory requirement. No exceptions.
- **SHOULD** — strongly recommended. Deviation requires justification.
- **MAY** — optional. Included for guidance.

### 1.5 Requirement Numbering Convention
Requirements follow a hierarchical numbering scheme:
```
R[DD].[NN].[SS]
  DD = Domain number (01–99)
  NN = Requirement number within domain (01–99)
  SS = Sub-requirement (01–99)
```
Example: R03.02.01 = Domain 3, Requirement 2, Sub-requirement 1.

Non-Functional Requirements are prefixed NFR.  
Constraints are prefixed C.  
Domain Entity Definitions are prefixed DE.  
Scope Decisions are prefixed S.  
Vision Statement is prefixed V.  
User Personas are prefixed UP.  
Closed Decisions are prefixed CD (formerly Open Questions, now resolved).

### 1.6 Location Identifier Convention
All Farm, Field, and Plot records use a three-part hierarchical identifier:

```
[FarmCode].[FieldCode].[PlotNumber]

FarmCode   — alphanumeric, starts with a letter  (e.g. B, M, BAG)
FieldCode  — alphanumeric, starts with a letter  (e.g. F1, F2, RIV)
PlotNumber — numeric only                        (e.g. 1, 2, 12)

Full example:  B.F1.3   = Bagnan, Field 1, Plot 3
               M.F1.7   = Menzi, Field 1, Plot 7
```

**Abbreviation rules (display only — full identifier always stored):**
- Where a Farm has only one Field, the FieldCode MAY be omitted in display: `B.3`
- Where a worker is operating within a single known Farm and Field context, both MAY be omitted in work instructions: `Plot 3`
- The system SHALL always store and record the full three-part identifier regardless of display abbreviation
- The system SHALL resolve abbreviated references unambiguously from session context
- The parser SHALL treat a two-part reference (e.g. `B.3`) as FarmCode.PlotNumber when the Farm has exactly one Field

---

## 2. Vision Statement

### V01 — CropMan Vision
To provide farmers with an accessible, intelligent agronomy planning and monitoring tool that improves crop quality, reduces waste, and delivers continuity of supply — ultimately improving returns for growers and reducing food costs for consumers.

The system SHALL be designed to serve a single farming operation initially, with a clear pathway to cooperative, regional, and national scale.

---

## 3. User Personas

User Personas describe the real people who will interact with CropMan. They inform UI design, access control, and feature prioritisation. Personas are not requirements — they are the human context in which requirements must be satisfied.

### UP01 — The Owner Farmer (Terry)
A technically literate farm owner with deep agronomic and software knowledge. Manages multiple farms and crops simultaneously. Primary dispatcher and system administrator. Uses laptop and Android mobile. Has reliable connectivity. Needs full system visibility, analytical depth, and administrative control. Comfortable with complexity.

### UP02 — The Farm Spouse / Operations Manager (Noemi)
Manages cash transactions, local negotiations, and sales. Limited technical literacy but high practical intelligence. Primary device is Android mobile. Needs a brutally simple data entry interface — large buttons, dropdowns, minimal typing. SHALL never be confronted with technical complexity. Her accuracy and consistency is critical to financial data quality.

### UP03 — The Child Worker (BoomBoom, age 9)
Performs bounded physical tasks — weeding, harvesting Beans, Ampalaya, Okra, fruit bagging. Has a system user account in Phase 1 with Harvester role only. Demonstrates that the Role model must support very specific, limited capability sets. The Harvester role UI SHALL be designed to be operable by a user with limited literacy — large interaction targets, pictographic support, and minimal free-text input.

### UP04 — The Absentee Farm Owner (OFW / Expat)
An overseas worker or expat with capital and land but no physical presence on the farm. Dreams of a productive retirement to a working farm. Manages their operation entirely remotely via mobile. Needs high visibility, photo evidence of work executed, clear financial reporting, and trust in cooperative-managed local execution. May be in a different timezone. Notifications and alerts SHALL be asynchronous. This persona is the primary driver of Phase 2 remote management requirements.  
*Real-world validation: A developer encountered in transit managed his Indian farm entirely via WhatsApp — workers photographed plots before and after each job. CropMan formalises and extends this proven model.*

---

## 4. Domain Entity Definitions

Domain Entities are the core concepts the system manages. They are not requirements — they are the vocabulary of the system. All requirements are expressed in terms of these entities. Cross-references to implementing requirements are noted where applicable.

### DE01 — Agronomy Blueprint
A reusable, parameterisable crop knowledge template capturing the full sequence of activities, inputs, timings, and expected outcomes for a given crop under given conditions. A Blueprint represents accumulated agronomic knowledge. It is not tied to any specific plot, date, or farmer. It may be created from scratch, derived from historical Crop Plan data, or imported from external knowledge sources. It is the *recipe*, not the *meal*. Many valid Blueprints may exist for the same crop, representing different agronomic approaches.  
*Implemented by: Domain 2 (R02.01–R02.04), R12.02 (Blueprint State Machine).*

### DE02 — Crop Plan
A Blueprint instantiated against a specific Plot, with specific start and end dates, specific resource allocations, and specific targets. A Crop Plan is a live operational document — it can be monitored, deviated from, and completed. At completion it becomes historical data that can inform future Blueprints.

Relationship: `Blueprint + Plot + Parameters = Crop Plan`  
Learning loop: `Crop Plan + Outcomes = History → Better Blueprint`  
*Implemented by: Domain 3 (R03.01–R03.04), R12.03 (Crop Plan State Machine).*

### DE03 — Farm
A named land holding belonging to a Farmer, with a unique identifier. A Farm contains one or more Fields. A Farm has a location, general elevation range, and general attributes. Phase 1 farms: Bagnan (3 fields) and Menzi (1 field, with expansion anticipated).  
*Implemented by: R01.02.*

### DE04 — Field
A named, bounded area of land within a Farm, grouping one or more Plots that share common physical characteristics and management context. A Field is the natural unit for water source assignment, access classification, security risk recording, and reporting aggregation. A Field's boundary does not change once defined — changes in extent create a new Field record.  
*Implemented by: R01.06.*

### DE05 — Plot
A fixed, uniquely identified area of land within a Field. A Plot's physical boundary does not change once defined. It is the atomic unit of soil data, agronomic activity recording, and historical performance tracking. A Plot may be fully or partially allocated to one or more simultaneous Crop Plans via Plot Allocations. Plots are identified by the three-part hierarchical code defined in section 1.6.  
*Implemented by: R01.03, R12.02 (Plot State Machine).*

### DE06 — Plot Allocation
The assignment of a specific Plot, or defined portion of a Plot, to a specific Crop Plan for a defined period. A Plot Allocation records what portion of the plot is being used, the start date, and the expected end date. It is the junction entity between the physical world (Plot) and the planning world (Crop Plan). Enables intercropping — multiple simultaneous Crop Plans on one Plot.  
*Implemented by: R03.02.*

### DE07 — Plot Risk Profile
A recorded set of known biological, environmental, or physical risk factors specific to a Plot. Risk factors persist across seasons and inform Blueprint selection and agronomic intervention scheduling. Examples: BBTV/Aphid pressure, waterlogging risk, erosion vulnerability, wind exposure, topographical features that amplify pest pressure.  
*Implemented by: R01.04.*

### DE08 — Field Monitor
A trained individual — potentially an agricultural student, cooperative officer, or extension worker — who assists participating Farmers with data entry, validates observations, and ensures data completeness and quality. A Field Monitor does not own the data — the Farmer does. The Field Monitor is accountable for entry accuracy.  
*Implemented by: R08.01, R11.02.*

### DE09 — Seed Knowledge Base
The initial set of Agronomy Blueprints pre-populated into the system prior to first use. Authored from published agronomic sources and reviewed and approved by designated Moderators before being marked Active. All Seed Blueprints SHALL be clearly marked "Draft — Pending Field Validation" until confirmed by at least one complete crop cycle.  
*Implemented by: R02.04.*

### DE10 — Blueprint Moderator
A user granted authority to review, edit, approve, or deprecate Agronomy Blueprints. Moderator status may be granted by a Cooperative Administrator based on demonstrated data quality scores, professional credentials, or institutional affiliation (e.g. DA, DORSU Faculty of Agriculture). The relationship between Moderators and Blueprints is many-to-many.  
*Implemented by: R02.03, R11.02.*

### DE11 — Data Quality Score
A calculated metric assigned to each Grower reflecting the accuracy, completeness, and statistical plausibility of their historical data entries. Used to identify candidates for elevation to Moderator status and to weight data contributions in cross-farm analysis.  
*Implemented by: R08.03.*

### DE12 — Blueprint Lifecycle
The defined progression of states through which a Blueprint passes:
```
Draft → Under Review → Active → Superseded → Archived
```
A Draft Blueprint may be incomplete. It becomes Active only when approved by at least one Moderator. An Active Blueprint may be improved — creating a new Draft version — without removing the current Active version from use. All previous versions are retained for traceability. All Blueprint changes are attributed to a named Moderator and timestamped.  
*Implemented by: R02.02, R12.02 (Blueprint State Machine).*

### DE13 — Agrochemical Knowledge Base
A structured relational dataset recording: registered active ingredients, commercial brand products containing those ingredients, registered crop/pest/disease combinations, application rates and methods, pre-harvest intervals (PHI), and re-entry intervals. Sourced initially from Terry's cleaned LRAP dataset (2022 baseline). Subject to periodic review and update by Moderators.  
*Implemented by: R09.01.*

### DE14 — Treatment Decision Support
A query capability that, given an identified or suspected pest, disease, or stress condition on a specific crop, returns a ranked list of registered treatment options — active ingredients first, then commercial brands containing those ingredients — filtered by crop registration status. Flags PHI conflicts with the current Crop Plan harvest date and resistance risk based on recent application history on that plot.  
*Implemented by: R09.02.*

### DE15 — Input Price List
A maintained list of agronomic inputs — fertilisers, chemicals, seeds, labour rates — with a standard unit price per input. Used to calculate nominal input costs for a Crop Plan based on recommended application rates and plot area. Prices are editable by authorised users.  
*Implemented by: R06.01.*

### DE16 — Nominal Profitability Model
A calculated estimate of crop plan profitability based on standard input costs from the Price List, application rates, plot area, expected yield, and expected market price. Exportable as a spreadsheet allowing users to override unit costs and prices to model their actual conditions. Clearly labelled as an estimate, not an accounting record.  
*Implemented by: R06.03.*

### DE17 — Sales Transaction
A recorded produce sale against a completed or active Crop Plan — recording buyer name, quantity, unit price, and date. Feeds actual revenue into the profitability model.  
*Implemented by: R06.02.*

### DE18 — Market Price Reference
A maintained reference list of typical farm-gate prices per crop per unit. Updated periodically by authorised users. Used as the default revenue assumption in nominal profitability calculations. Growers may override with their actual achieved prices.  
*Implemented by: R06.02.*

### DE19 — Job
A discrete, assignable unit of farm work. Generated by a Blueprint activity schedule, a state transition trigger, a pest or disease alert, or manual creation by a Dispatcher. A Job has: unique identifier, type, description, required Role(s), target Farm, target Field, target Plot, target Crop Plan reference, scheduled date, priority, current status, assigned Farm Worker, completion evidence, and completion timestamp. Jobs are the atomic unit of the Job Queue.  
*Implemented by: R13.01, R12.04 (Job State Machine).*

### DE20 — Job Queue
The ordered collection of pending, assigned, in-progress, and recently completed Jobs across one or more Farms. The Job Queue is the primary operational planning view for a Dispatcher. It is filterable by farm, field, plot, crop plan, required role, assigned worker, and date range. It is orderable by due date, priority, and plot dependency chain.  
*Implemented by: R13.02.*

### DE21 — Farm Worker
A person who executes Jobs on the farm. Defined by: name, assigned Roles, associated Farm(s), contact details, employment type (permanent / casual / family), and preferred notification method. A Farm Worker is not necessarily a system user — they may exist solely for job allocation and labour cost tracking purposes. A Farm Worker who is also a system user has a linked User account. Casual workers are recordable with day rate for labour cost attribution against Crop Plans.  
*Implemented by: R13.05.*

### DE22 — Job Evidence Record
Photographic or other evidence attached to a Job record documenting the condition of a plot or the execution of a task. A Job Evidence Record contains: photo(s), timestamp, GPS location of capture, submitting user or worker identifier, job stage marker (Before / During / After), and optional notes. Evidence may be submitted by the assigned worker directly or recorded by a Dispatcher on their behalf. Evidence records form a permanent visual audit trail of farm operations.  
*Implemented by: R13.06.*

### DE23 — Field (Domain Entity)
*Note: Field as a domain entity is defined here for completeness in the DE numbering sequence. Full definition is at DE04 above.*

### DE24 — Crop Water Requirement (CWR)
The volume of water required per unit area per unit time to maintain a crop at its target growth rate for a given growth stage. Expressed in millimetres per day (mm/day) — equivalent to litres per square metre per day (L/m²/day) — with both units displayed to the user. CWR is defined per crop growth stage in the Agronomy Blueprint, not as a single fixed value. It varies from low demand at seedling stage through peak demand at flowering/fruiting to reduced demand at maturation. CWR is agronomic knowledge, not operational data — it belongs in the Blueprint.  
*Implemented by: R14.01, R02.01.*

### DE25 — Soil Moisture Reading
A timestamped measurement of volumetric soil moisture content at a specific Plot, recorded manually from a handheld probe in Phase 1. A reading contains: plot reference, depth of measurement, moisture percentage (%), timestamp, and recording user. Multiple readings per plot build a time-series used by the irrigation scheduling engine. The data model SHALL support automated sensor input in a future phase without structural change.  
*Implemented by: R14.03.*

### DE26 — CompetencyType
A defined category of operational skill or qualification that a Farm Worker must hold before being allocated certain Job types. A CompetencyType has a name, description, and an expiry policy — some competencies are permanent once achieved, others require periodic renewal. Examples: Chemical Spraying, Tractor Operation, Harvest Handling, First Aid.  
*Implemented by: R15.01.*

### DE27 — WorkerCompetencyRecord
A recorded assessment outcome confirming that a specific Farm Worker has achieved a specific CompetencyType. Contains: farm worker reference, competency type, pass/fail result, assessment date, certifying Training Officer, expiry date (if applicable), and notes. A worker may hold many competency records. Only active, non-expired competency records are considered valid for Job allocation checks.  
*Implemented by: R15.02, R15.03.*

---

## Domain 1 — Master Data

### R01.01 — Farmer
R01.01.01 — The system SHALL maintain a record for each registered Farmer including: full name, contact details, preferred language, farm locations, and role assignments.  
R01.01.02 — Each Farmer SHALL have a unique system identifier.  
R01.01.03 — A Farmer SHALL be associated with one or more Farms.

### R01.02 — Farm
R01.02.01 — The system SHALL maintain a record for each Farm including: name, unique code abbreviation, primary location, elevation above sea level, general soil description, and owning Farmer.  
R01.02.02 — Farm location SHALL be recorded as a Google Plus Code with derived WGS84 latitude/longitude coordinates stored by the system.  
R01.02.03 — Farm elevation SHALL be recorded in metres above sea level.  
R01.02.04 — A Farm SHALL contain one or more Fields.  
R01.02.05 — Farm codes SHALL be unique across the system to support future multi-tenant operation.

### R01.03 — Plot
R01.03.01 — The system SHALL maintain a record for each Plot including: plot identifier, parent Field, parent Farm, area, location, elevation, slope classification, aspect, soil type, soil analysis data, and current status.  
R01.03.02 — Plot identifier SHALL follow the three-part hierarchical convention defined in section 1.6: FarmCode.FieldCode.PlotNumber (e.g. B.F1.3, M.F1.7).  
R01.03.03 — Plot location SHALL be recorded as a Google Plus Code centrepoint minimum. A GeoJSON polygon boundary SHALL be supported and is strongly recommended.  
R01.03.04 — Plot area SHALL be recorded in square metres as a whole integer. The system SHALL derive and display a hectare equivalent where contextually useful (1 ha = 10,000 m²). Phase 1 plots are expected to range from tens to thousands of square metres; some may exceed 10,000 m².  
R01.03.05 — Plot slope SHALL be recorded as one of: Flat / Gentle / Moderate / Steep / Very Steep.  
R01.03.06 — Plot aspect SHALL record the compass direction of the prevailing downslope face.  
R01.03.07 — Soil type SHALL be recorded using a standard classification (e.g. Sandy Loam, Clay Loam, Silty Clay).  
R01.03.08 — Soil analysis data SHALL be recordable per plot including: pH, nitrogen, phosphorus, potassium, organic matter percentage, and date of analysis.  
R01.03.09 — A Plot's physical boundary SHALL NOT be altered once Crop Plan history exists against it. Subdivision or expansion SHALL create new Plot records.  
R01.03.10 — Plot elevation SHALL be recorded in metres above sea level.  
*Note: Water access has been moved to Field level (R01.06.05). Plot inherits its Field's primary water source. Individual plot-level water access overrides MAY be recorded where a plot differs from its Field.*

### R01.04 — Plot Risk Profile
R01.04.01 — Each Plot SHALL support one or more recorded Risk Factors.  
R01.04.02 — A Risk Factor SHALL include: risk type, severity rating, description, date first recorded, and recording user.  
R01.04.03 — Risk Factor types SHALL include as minimum: Pest Pressure, Disease Pressure, Wind Exposure, Flooding Risk, Erosion Risk, Drought Risk, Topographical Hazard.  
R01.04.04 — Plot Risk Profiles SHALL be visible during Crop Plan creation and SHALL influence Blueprint recommendations where applicable.  
R01.04.05 — Risk Factors SHALL persist across seasons unless explicitly resolved by an authorised user.

### R01.05 — Crop Master Data
R01.05.01 — The system SHALL maintain a master list of crop types including: common name, local name(s), scientific name, crop category, typical growth duration, and general agronomic notes.  
R01.05.02 — Phase 1 crop list SHALL include as minimum: Lakatan Banana, Papaya, Alugbati, Ampalaya, String Beans, Camote, Sweet Corn, Eggplant, Peanuts, Okra, Melon.  
R01.05.03 — New crop types SHALL be addable by authorised users without system modification.

### R01.06 — Field
R01.06.01 — The system SHALL maintain a record for each Field including: field identifier, parent Farm, name, area, location, elevation, soil type, water source, vehicle accessibility, security risk profile, and current status.  
R01.06.02 — Field identifier SHALL follow the convention: FarmCode.FieldCode (e.g. B.F1, M.F1). FieldCode SHALL start with a letter and be unique within its parent Farm.  
R01.06.03 — Field location SHALL be recorded as a Google Plus Code centrepoint minimum. A GeoJSON polygon boundary SHALL be supported and is strongly recommended.  
R01.06.04 — Field area SHALL be recorded in square metres as a whole integer, with hectare equivalent derived for display.  
R01.06.05 — Field water source SHALL be recorded as one or more of: None / River / Tap / Carried (e.g. IBC totes / bowser). Multiple sources MAY be recorded per Field. The data model SHALL support assignment of additional sources per field in future without structural change.  
R01.06.06 — Field vehicle accessibility SHALL be recorded as one of: Full Vehicle Access / Foot and Light Vehicle Only / Foot Access Only / No Access.  
R01.06.07 — Field elevation SHALL be recorded in metres above sea level.  
R01.06.08 — Field soil type SHALL be recorded using a standard classification. Individual plots within the field MAY record a more specific soil type where they differ from the field-level classification.  
R01.06.09 — A Field SHALL contain one or more Plots.  
R01.06.10 — A Field's physical boundary SHALL NOT be altered once Plot or Crop Plan history exists against it. Changes in extent SHALL create a new Field record.

### R01.07 — Field Security Risk Profile
R01.07.01 — Each Field SHALL support one or more recorded Security Risk entries.  
R01.07.02 — Security Risk types SHALL include as minimum: Crop Theft, Equipment Theft, NPA Activity, Wildlife Damage, Other.  
R01.07.03 — Each Security Risk entry SHALL record: risk type, severity (Low / Medium / High), description, date first recorded, and recording user.  
R01.07.04 — Each Field SHALL support recording of active Security Mitigations including: mitigation type, description, date implemented, and responsible person.  
R01.07.05 — Security Mitigation types SHALL include as minimum: On-site Worker Residence, Perimeter Fencing, Lighting, Guard/Watchman, Other.  
R01.07.06 — Field Security Risk Profiles SHALL be visible to Dispatchers during Job allocation to inform deployment decisions.  
R01.07.07 — Security Risk entries SHALL persist until explicitly resolved by an authorised user.

---

## Domain 2 — Knowledge Base (Blueprints)

### R02.01 — Blueprint Management
R02.01.01 — The system SHALL support creation, editing, versioning, and archiving of Agronomy Blueprints.  
R02.01.02 — A Blueprint SHALL be associated with one crop type and one or more applicable growing conditions.  
R02.01.03 — Multiple Blueprints SHALL be supported for the same crop type representing different agronomic approaches (e.g. conventional, low-input, regenerative).  
R02.01.04 — A Blueprint SHALL contain as minimum: crop type, target growing conditions, activity schedule, input schedule, pest and disease monitoring schedule, expected yield range, quality indicators, and Crop Water Requirement schedule by growth stage.  
R02.01.05 — Blueprint activity and input schedules SHALL be expressed in relative time from planting date, not fixed calendar dates, to enable reuse across seasons.  
R02.01.06 — Blueprints SHALL support conditional steps — activities triggered by plot risk factors or environmental conditions rather than fixed schedules.  
R02.01.07 — All Blueprint content SHALL be stored as structured data, not free text, to support multilingual rendering.

### R02.02 — Blueprint Lifecycle Management
R02.02.01 — Every Blueprint SHALL have a lifecycle status: Draft / Under Review / Active / Superseded / Archived.  
R02.02.02 — A Blueprint SHALL only be usable in Crop Plan creation when its status is Active.  
R02.02.03 — Promotion from Draft to Active SHALL require approval by at least one Moderator.  
R02.02.04 — Improving an Active Blueprint SHALL create a new Draft version. The existing Active version SHALL remain available until the new version is approved.  
R02.02.05 — All Blueprint versions SHALL be retained permanently for traceability.  
R02.02.06 — Every Blueprint change SHALL record: changed by, date, previous value, new value, and reason for change.

### R02.03 — Moderator Management
R02.03.01 — The system SHALL support the assignment of Moderators to Blueprints.  
R02.03.02 — The relationship between Moderators and Blueprints SHALL be many-to-many.  
R02.03.03 — A Moderator SHALL be able to approve, reject, or request revision of a Blueprint under review.  
R02.03.04 — Moderator status SHALL be assignable by a Cooperative Administrator based on Data Quality Score, professional credentials, or institutional affiliation.  
R02.03.05 — All Moderator actions SHALL be timestamped and attributed.

### R02.04 — Seed Knowledge Base
R02.04.01 — The system SHALL be pre-populated with Draft Blueprints for all Phase 1 crops prior to first operational use.  
R02.04.02 — Seed Blueprints SHALL be clearly marked "Draft — Pending Field Validation" until approved by a Moderator following at least one complete crop cycle.  
R02.04.03 — Seed Blueprint content SHALL be sourced from published agronomic references and reviewed by the Farm Owner and a designated agronomic advisor before promotion to Active. The designated agronomic advisor SHALL be a system configuration value — any user with Moderator status may be assigned. This is not hardcoded.

---

## Domain 3 — Crop Planning

### R03.01 — Crop Plan Creation
R03.01.01 — The system SHALL enable creation of a Crop Plan by selecting: an Active Blueprint, one or more Plot Allocations, a planned start date, and a target harvest date.  
R03.01.02 — On creation, the system SHALL generate a full activity schedule by applying Blueprint relative timings to the planned start date.  
R03.01.03 — The system SHALL warn the user if planned Plot Allocations conflict with existing active Crop Plans on the same plots.  
R03.01.04 — A Crop Plan SHALL display its nominal profitability estimate at creation time based on DE16.  
R03.01.05 — A Crop Plan SHALL be editable after creation by authorised users. All edits SHALL be logged.

### R03.02 — Plot Allocation
R03.02.01 — A Crop Plan SHALL support allocation to one or more Plots.  
R03.02.02 — A Plot SHALL support simultaneous allocation to more than one Crop Plan to enable intercropping.  
R03.02.03 — A Plot Allocation SHALL record: plot, portion of plot used (percentage or area in square metres), start date, and expected end date.  
R03.02.04 — The system SHALL display a visual plot utilisation calendar showing all active and planned allocations per plot.

### R03.03 — Succession Planning
*Supply continuity calendar display requirements are canonical in R07.01. This section covers the planning workflow only.*

R03.03.01 — The system SHALL support succession planting — multiple staggered Crop Plans for the same crop across different plots or time periods.  
R03.03.02 — The system SHALL enable what-if planning — allowing a user to model the effect of adding or adjusting a Crop Plan on the supply continuity calendar before committing.  
*See R07.01 for Supply Continuity Calendar display requirements.*

### R03.04 — Crop Plan History
R03.04.01 — Completed Crop Plans SHALL be retained permanently as historical records.  
R03.04.02 — Historical Crop Plans SHALL be available as a reference source when creating new Blueprints or new Crop Plans.  
R03.04.03 — The system SHALL display crop history per plot showing all previous Crop Plans, outcomes, and interventions.

---

## Domain 4 — Operational Monitoring

### R04.01 — Activity and Intervention Recording
R04.01.01 — The system SHALL enable recording of planned and unplanned activities against an active Crop Plan including: activity type, date, plot, inputs used, quantity, application method, operator, and notes.  
R04.01.02 — The system SHALL differentiate between planned activities (from the Blueprint schedule) and unplanned interventions (reactive responses).  
R04.01.03 — The ratio of planned to unplanned interventions SHALL be trackable as a metric of proactive agronomy performance.  
R04.01.04 — Overdue planned activities SHALL be surfaced prominently on the user dashboard.

### R04.02 — Pest and Disease Recording
R04.02.01 — The system SHALL enable recording of pest and disease observations against a Plot including: date, observed pest or disease, severity rating, affected area, and recording user.  
R04.02.02 — Pest and disease observations SHALL be linkable to the Treatment Decision Support workflow (DE14).  
R04.02.03 — Repeated observations of the same pest or disease on a plot SHALL be flagged as a potential Plot Risk Profile update.

### R04.03 — Chemical Application Recording
R04.03.01 — The system SHALL record all chemical applications including: product name, active ingredient, application rate, volume prepared, area treated, date, operator, and Crop Plan reference.  
R04.03.02 — The system SHALL automatically calculate and display the resulting Pre-Harvest Interval end date for each chemical application.  
R04.03.03 — The system SHALL warn the operator if a chemical application would result in a PHI end date that falls after the planned harvest date.  
R04.03.04 — The system SHALL track cumulative applications of each active ingredient per plot per season to support resistance management monitoring.

### R04.04 — Equipment Tracking
R04.04.01 — The system SHALL support recording of equipment usage against Crop Plan activities including mobile equipment (e.g. mobile chicken pens, sprayers).  
R04.04.02 — Equipment records SHALL include equipment name, type, and operational status.  
R04.04.03 — Equipment downtime SHALL be recordable with reason, to provide context for missed planned activities.

---

## Domain 5 — Harvest and Outcomes

### R05.01 — Harvest Recording
R05.01.01 — The system SHALL enable recording of harvest events against a Crop Plan including: date, plot, quantity harvested by unit, quality grade, and recording user.  
R05.01.02 — Multiple harvest events SHALL be supported per Crop Plan to accommodate crops with extended or staggered harvest periods.  
R05.01.03 — Recorded harvest yield SHALL be validated against the statistically expected range for the crop type, plot size, and agronomic inputs applied.  
R05.01.04 — Where a recorded yield falls outside expected ranges, the system SHALL prompt the user to confirm or provide an explanation before saving.  
R05.01.05 — Expected yield ranges SHALL be derived from historical data where available and from published agronomic benchmarks initially.

### R05.02 — Quality Recording
R05.02.01 — Each harvest event SHALL support a quality grade recording on a numerical scale of 1 to 5, where 1 is the highest quality (premium) and 5 is the lowest (reject/culls). This convention is consistent with standard DA and market grading practice.  
R05.02.02 — Quality grade definitions — describing what each grade represents for a given crop — SHALL be configurable per crop type by authorised users.  
R05.02.03 — Quality trends per plot and per Blueprint SHALL be reportable over time.

### R05.03 — Crop Plan Completion and Scoring
R05.03.01 — A Crop Plan SHALL be closeable as Completed once all harvest events are recorded.  
R05.03.02 — On completion, the system SHALL calculate: actual yield vs planned yield variance, actual input cost vs nominal cost variance, actual revenue vs projected revenue variance, and overall plan performance score.  
R05.03.03 — Completed Crop Plan scores SHALL feed into the Blueprint improvement feedback loop.  
R05.03.04 — Completed Crop Plan data SHALL contribute to the Grower's Data Quality Score (DE11).

---

## Domain 6 — Financial Management

### R06.01 — Input Cost Tracking
R06.01.01 — The system SHALL maintain an Input Price List (DE15) of agronomic inputs with standard unit prices.  
R06.01.02 — Input prices SHALL be editable by authorised users.  
R06.01.03 — The system SHALL calculate nominal input costs for each Crop Plan based on Blueprint-recommended application rates, plot area, and Input Price List prices.  
R06.01.04 — Actual input costs MAY be recorded against Crop Plan activities to enable actual vs nominal variance reporting.

### R06.02 — Revenue Tracking
R06.02.01 — The system SHALL maintain a Market Price Reference (DE18) of typical farm-gate prices per crop.  
R06.02.02 — Market prices SHALL be updatable by authorised users.  
R06.02.03 — Sales Transactions (DE17) SHALL be recordable against completed or active Crop Plans.  
R06.02.04 — Recorded Sales Transactions SHALL feed actual revenue figures into profitability reporting.

### R06.03 — Profitability Reporting
R06.03.01 — The system SHALL calculate and display nominal profitability per Crop Plan as: projected revenue minus nominal input costs.  
R06.03.02 — Where actual data is available, actual profitability SHALL be calculated and displayed alongside nominal profitability.  
R06.03.03 — Profitability SHALL be reportable per plot, per field, per crop type, per farm, and per season.  
R06.03.04 — Profitability reports SHALL be exportable as spreadsheets with user-editable cost and price assumptions.  
R06.03.05 — All profitability figures SHALL be clearly labelled as estimates based on standard prices unless actual transaction data has been recorded.

### R06.04 — Cash Flow Forecasting
R06.04.01 — The system SHALL generate a forward cash flow forecast based on active and planned Crop Plans, projected harvest dates, expected yields, and Market Price Reference data.  
R06.04.02 — The cash flow forecast SHALL support what-if scenario modelling — allowing a user to adjust planned crop areas, harvest dates, or prices and immediately see the impact on projected cash flow.  
R06.04.03 — Cash flow forecasts SHALL be displayable as a timeline view and exportable as a spreadsheet.

---

## Domain 7 — Reporting and Intelligence

### R07.01 — Supply Continuity Calendar
*Canonical location for supply continuity display requirements. See R03.03 for succession planning workflow.*

R07.01.01 — The system SHALL display a visual supply continuity calendar showing projected harvest periods for all crops across all active Crop Plans.  
R07.01.02 — The calendar SHALL highlight supply gaps — periods where no harvest is projected for a given crop.  
R07.01.03 — The calendar SHALL support filtering by crop type, farm, field, and plot.  
R07.01.04 — The calendar SHALL be the primary planning tool for succession planting decisions.

### R07.02 — Operational Dashboard
R07.02.01 — The system SHALL provide a dashboard displaying: active Crop Plans and their current stage, overdue activities, upcoming scheduled activities within 7 days, active pest and disease alerts, and equipment status.  
R07.02.02 — The dashboard SHALL be the default landing screen on application launch.  
R07.02.03 — Dashboard alerts SHALL be prioritised by urgency and actionable with a single interaction.

### R07.03 — Performance Reporting
R07.03.01 — The system SHALL report yield performance per plot over time showing trends across seasons.  
R07.03.02 — The system SHALL report Blueprint performance — comparing actual outcomes of Crop Plans using the same Blueprint to identify best-practice conditions.  
R07.03.03 — The system SHALL report the ratio of planned to unplanned interventions per Crop Plan as a proactive agronomy score.  
R07.03.04 — Performance reports SHALL be designed to generate credible longitudinal evidence suitable for cooperative and DA stakeholder use in future phases.

### R07.04 — Blueprint Feedback Loop
R07.04.01 — The system SHALL surface completed Crop Plan outcomes to Blueprint Moderators as suggested improvement data.  
R07.04.02 — Where multiple Crop Plans using the same Blueprint show consistent deviation from Blueprint expectations, the system SHALL generate a Blueprint review recommendation.

---

## Domain 8 — User Management

### R08.01 — User Roles
R08.01.01 — The system SHALL support the following user roles as minimum:

| Role | Description |
|---|---|
| System Administrator | Full system access. Manages all configuration. |
| Cooperative Administrator | Manages farmers, moderators, and cooperative-level data. |
| Farm Owner / Grower | Full access to own farm data. Data entry responsibility. |
| Blueprint Moderator | Reviews and approves Blueprints. May hold other roles simultaneously. |
| Field Monitor | Assisted data entry on behalf of a designated Farmer. |

R08.01.02 — A user MAY hold more than one role simultaneously.  
R08.01.03 — Role assignments SHALL be manageable by Cooperative Administrators and above.  
R08.01.04 — All user actions SHALL be attributable to a named user with timestamp.

### R08.02 — Data Ownership and Privacy
R08.02.01 — Farm and Crop Plan data SHALL be owned by the Farmer to whom it belongs.  
R08.02.02 — A Farmer's data SHALL NOT be visible to other Farmers without explicit consent.  
R08.02.03 — Aggregated and anonymised data MAY be used for cooperative-level reporting with Farmer consent.  
R08.02.04 — The system SHALL comply with the Philippine Data Privacy Act (Republic Act 10173).

### R08.03 — Data Quality Scoring
R08.03.01 — The system SHALL maintain a Data Quality Score (DE11) for each Grower.  
R08.03.02 — The score SHALL be calculated from: data completeness, yield plausibility, input recording consistency, and harvest recording frequency.  
R08.03.03 — Data Quality Scores SHALL be visible to Cooperative Administrators.  
R08.03.04 — Data Quality Scores SHALL be usable as a criterion for Moderator elevation.

---

## Domain 9 — Agrochemical Knowledge Base

### R09.01 — Agrochemical Data Management
R09.01.01 — The system SHALL maintain a structured Agrochemical Knowledge Base (DE13) sourced from Terry's cleaned LRAP dataset (2022 baseline) as the initial data load.  
R09.01.02 — The Knowledge Base SHALL record: active ingredient, mode of action, registered crop(s), registered pest(s) and disease(s), commercial brand names, application rate, application method, pre-harvest interval, and re-entry interval.  
R09.01.03 — The Knowledge Base SHALL be updatable by authorised Moderators.  
R09.01.04 — Each Knowledge Base entry SHALL record data source, version date, and last reviewed date.  
R09.01.05 — Known data gaps SHALL be flagged explicitly within the Knowledge Base.

### R09.02 — Treatment Decision Support
R09.02.01 — The system SHALL provide a Treatment Decision Support query (DE14) accessible from a pest or disease observation record.  
R09.02.02 — Given a crop and an identified or suspected pest or disease, the system SHALL return all registered active ingredients and associated commercial brands.  
R09.02.03 — Results SHALL be grouped by active ingredient, displaying all brands containing that ingredient — enabling substitution where a specific brand is unavailable.  
R09.02.04 — The system SHALL flag any recommended treatment where the resulting PHI end date would fall after the Crop Plan's planned harvest date.  
R09.02.05 — The system SHALL display a resistance risk warning where the same active ingredient has been applied to the same plot more than a configurable threshold within a single season. The threshold SHALL be configurable per active ingredient, allowing stricter limits for higher-resistance-risk chemistries.  
R09.02.06 — A non-liability disclaimer SHALL be displayed and acknowledged by the user before Treatment Decision Support results are shown.

### R09.03 — Resistance Management
R09.03.01 — The system SHALL track cumulative active ingredient applications per plot per crop plan.  
R09.03.02 — Where repeat applications of the same mode of action are detected, the system SHALL recommend rotation to an alternative mode of action.  
R09.03.03 — Mode of action classification SHALL be included in the Agrochemical Knowledge Base.

---

## Domain 10 — Weather and Environmental Monitoring

### R10.01 — Weather Recording
R10.01.01 — The system SHALL support manual recording of weather observations at Farm level including: date, rainfall estimate (mm), wind strength, wind direction, temperature estimate, and notable weather events.  
R10.01.02 — Weather observations SHALL be recordable at Field or Plot level where conditions differ significantly within a Farm.  
R10.01.03 — Weather recording SHALL be simple and fast — optimised for entry in the field on a mobile device.

### R10.02 — Environmental Risk Correlation
R10.02.01 — The system SHALL correlate recorded weather events with subsequent pest and disease observations at plot level.  
R10.02.02 — Where a wind event is recorded at a Farm containing plots with known wind-borne pest risk factors, the system SHALL generate a proactive monitoring alert for those plots.  
R10.02.03 — Over time, the system SHALL build a correlation dataset between weather patterns and pest/disease pressure per plot to inform proactive Blueprint scheduling.

### R10.03 — Topographical Attributes
R10.03.01 — Plot topographical attributes — slope, aspect, elevation, wind exposure classification — SHALL be permanent Plot attributes recorded under Domain 1 (R01.03).  
R10.03.02 — Topographical attributes SHALL be used in combination with weather observations to generate plot-specific risk alerts.

---

## Domain 11 — Role Based Access Control (RBAC)

### Formal Definition
A User may hold many Roles. A Role authorises many Actions. The set of Actions permitted to a User is the union of all Actions authorised by all of that User's Roles — with no duplicate Actions. This is a transitive permission relation:

```
Permitted Actions(User) = UNION { Actions(Role) | Role ∈ Roles(User) }
```

### R11.01 — User and Role Management
R11.01.01 — The system SHALL maintain a User record for every person who interacts directly with the system.  
R11.01.02 — Every User SHALL be assigned one or more Roles.  
R11.01.03 — The set of Actions a User may perform SHALL be the union of all Actions permitted by all of their assigned Roles. No action SHALL be duplicated — a User either has permission or does not.  
R11.01.04 — Role assignments SHALL be manageable by users holding the System Administrator or Cooperative Administrator role only.  
R11.01.05 — Every Role SHALL have a defined, documented set of permitted Actions.  
R11.01.06 — Actions SHALL be defined at the system level and SHALL NOT be hardcoded — new Actions SHALL be addable without code change.  
R11.01.07 — A User's effective permission set SHALL be calculable and displayable by a System Administrator at any time.

### R11.02 — Phase 1 Role Definitions

| Role | Description | Key Permitted Actions |
|---|---|---|
| System Administrator | Full system access | All actions |
| Cooperative Administrator | Manages farmers, roles, moderators | User management, role assignment, cooperative reporting |
| Farm Owner | Full access to own farm data | All farm, field, plot, crop plan, financial actions on own data |
| Blueprint Moderator | Reviews and approves Blueprints | Blueprint review, approve, reject, supersede |
| Dispatcher | Allocates and manages Jobs | Create jobs, assign workers, view job queue, record completion |
| Crop Agronomist | Authors and edits Blueprints | Blueprint create, edit, submit for review |
| Crop Sprayer | Records chemical applications | Record spray interventions, access treatment decision support |
| Harvester | Records harvest events | Record harvest, record yield, record quality grade |
| Data Entry Operator | General data entry | Record observations, weather, basic crop plan updates |
| Training Officer | Certifies worker competency assessments | Record competency assessments, pass/fail workers, view competency records |
| Field Monitor | Assisted entry on behalf of farmer | Data entry actions on assigned farmer's records |
| Sales Recorder | Records sales transactions | Record sales, update market prices |
| Read Only | View access only | View all permitted records, no create/edit/delete |

R11.02.01 — Phase 1 founding team role assignments SHALL be:

| Person | Roles |
|---|---|
| Terry | System Administrator, Farm Owner, Blueprint Moderator, Dispatcher, Crop Agronomist, Crop Sprayer |
| Noemi | Farm Owner, Sales Recorder, Data Entry Operator |
| BoomBoom | Harvester |

R11.02.02 — The Harvester role UI SHALL present a simplified interface appropriate for a user with limited literacy — large interaction targets, pictographic support, and minimal free-text input.

### R11.03 — Action Enforcement
R11.03.01 — Every system operation that creates, modifies, or deletes data SHALL verify the requesting User's permission before execution.  
R11.03.02 — Permission failures SHALL return a clear, user-friendly message indicating the action is not permitted — not a technical error.  
R11.03.03 — All permission failures SHALL be logged with: user, attempted action, target object, and timestamp.  
R11.03.04 — No operation SHALL be executable by an unauthenticated user except login and password reset.  
R11.03.05 — The REST API SHALL enforce RBAC at the API layer — it SHALL NOT rely solely on the frontend to enforce permissions.

### R11.04 — Audit Trail
R11.04.01 — Every data-modifying action SHALL be logged with: user, role used, action, target object, timestamp, previous value, and new value.  
R11.04.02 — Audit logs SHALL be immutable — no user, including System Administrators, SHALL be able to delete or modify audit log entries.  
R11.04.03 — Audit logs SHALL be queryable by System Administrators and Cooperative Administrators.

---

## Domain 12 — State Machine and State Transition Control

### Formal Definition
Key system objects have a defined lifecycle represented as a finite set of States. An Operation that changes an object's state is only permitted if the object is currently in a valid predecessor state for that operation.

```
Operation permitted IF: CurrentState(Object) ∈ ValidPredecessorStates(Operation)
```

State transitions are also role-controlled — a state change requires both a valid current state AND a user with the required Role.

### R12.01 — General State Machine Principles
R12.01.01 — The system SHALL maintain a current State for all Tier 1 objects: Plots, Crop Plans, Blueprints, and Jobs.  
R12.01.02 — State transition rules SHALL be stored as configuration data — a State Transition Matrix — not hardcoded.  
R12.01.03 — Every state transition SHALL be logged with: object, previous state, new state, triggering operation, user, and timestamp.  
R12.01.04 — Attempting an operation on an object in an invalid state SHALL produce a clear user-facing message explaining why the operation is not permitted and what state the object must be in.  
R12.01.05 — State transitions MAY be triggered automatically by system events or manually by an authorised user.

### R12.02 — Plot State Machine

```
Unregistered → Registered → Being Prepared → Ready to Plant →
Planted → Growing → Ready to Harvest → Harvested → Resting →
[back to Ready to Plant for next cycle]
```

| State | Description |
|---|---|
| Unregistered | Plot defined but not yet validated |
| Registered | Plot validated, attributes recorded, ready for planning |
| Being Prepared | Land preparation in progress |
| Ready to Plant | Preparation complete, awaiting planting |
| Planted | Crop sown or transplanted |
| Growing | Crop in active growth phase |
| Ready to Harvest | Crop assessed as ready |
| Harvested | Harvest complete |
| Resting | Post-harvest rest or fallow period |

R12.02.01 — A Plot SHALL NOT be moved to Planted state until its state is Ready to Plant.  
R12.02.02 — A Plot SHALL NOT be moved to Ready to Harvest until its state is Growing.  
R12.02.03 — A Crop Plan SHALL NOT be created against a Plot in Being Prepared state or earlier without a Dispatcher or Farm Owner override with mandatory reason recording.

### R12.03 — Crop Plan State Machine

```
Draft → Approved → Active → Suspended → Completed → Archived
                      ↓
                   Cancelled
```

| State | Description |
|---|---|
| Draft | Being created, not yet approved |
| Approved | Reviewed and approved, ready to activate |
| Active | Currently being executed |
| Suspended | Temporarily paused |
| Completed | All harvest events recorded and plan closed |
| Cancelled | Abandoned — reason mandatory |
| Archived | Moved to historical record |

R12.03.01 — A Crop Plan SHALL NOT be set to Active until it has been Approved by a Farm Owner or Dispatcher.  
R12.03.02 — Cancellation of an Active Crop Plan SHALL require a mandatory reason and SHALL be logged permanently.  
R12.03.03 — A Suspended Crop Plan SHALL generate a dashboard alert until resumed or cancelled.

### R12.04 — Job State Machine

```
Generated → Assigned → Acknowledged → In Progress →
Completed → Verified
               ↓
            Rejected (returns to Assigned)
```

| State | Description |
|---|---|
| Generated | Created, not yet assigned |
| Assigned | Allocated to a Farm Worker |
| Acknowledged | Worker confirmed receipt |
| In Progress | Worker has started — evidence submitted |
| Completed | Worker submitted completion evidence |
| Verified | Dispatcher confirmed completion |
| Rejected | Dispatcher rejected — returns to Assigned |

R12.04.01 — A Job SHALL NOT be set to Verified without at least one completion evidence record attached.  
R12.04.02 — A Rejected Job SHALL notify the assigned worker and SHALL require a mandatory Dispatcher note.  
R12.04.03 — Job state transitions SHALL automatically trigger dependent Job generation where defined in the Blueprint dependency chain.

### R12.05 — Dependency Chain and Backwards Planning
R12.05.01 — Jobs and Plot state transitions SHALL support a dependency model — a Job or state transition may be designated as a prerequisite for one or more successor Jobs.  
R12.05.02 — Given a target goal state, the system SHALL be capable of calculating the latest permissible start date for each predecessor state and Job in the dependency chain.  
R12.05.03 — Where the calculated start date for a prerequisite activity has already passed, the system SHALL generate an alert indicating the target goal date is at risk.  
*Note: Full automated backwards-chaining planning is a Phase 2 capability. Phase 1 SHALL implement the dependency data model. The planning engine SHALL be built in Phase 2 on this foundation.*

---

## Domain 13 — Job Queue and Workflow Engine

### Formal Definition
The Job Queue is a prioritised, role-filtered collection of work to be executed across one or more Farms. A Dispatcher pulls Jobs from the Queue and allocates them to Farm Workers with the required Roles. Workers execute Jobs and submit completion evidence. Completion triggers state transitions which may generate successor Jobs.

```
Blueprint Schedule / State Transition / Alert / Manual
                          ↓
                    Job Generated
                          ↓
                    Job Queue (ordered, prioritised)
                          ↓
                 Dispatcher reviews Queue
                          ↓
              Filter by required Role → available Workers
                          ↓
                   Job Assigned to Worker
                          ↓
              Worker executes → submits evidence
                          ↓
                 Dispatcher verifies completion
                          ↓
              State Transition triggered →
              Successor Jobs generated if applicable
```

### R13.01 — Job Generation
R13.01.01 — The system SHALL automatically generate Jobs from active Crop Plan Blueprint schedules at a configurable lead time before their due date. The lead time SHALL be a system-level configuration value, defaulting to 7 days.  
R13.01.02 — The system SHALL automatically generate Jobs from state transition triggers.  
R13.01.03 — The system SHALL automatically generate Jobs from pest, disease, and weather alert events where the Blueprint defines a response protocol.  
R13.01.04 — A Dispatcher or Farm Owner SHALL be able to manually generate ad hoc Jobs against any active Crop Plan.  
R13.01.05 — Every generated Job SHALL inherit its required Role(s) from the Blueprint activity definition or from manual specification at creation.

### R13.02 — Job Queue Management
R13.02.01 — The system SHALL present a Job Queue view to Dispatchers showing all Jobs in Generated and Assigned states.  
R13.02.02 — The Job Queue SHALL be filterable by: farm, field, plot, crop plan, required role, assigned worker, due date range, and priority.  
R13.02.03 — The Job Queue SHALL be orderable by: due date, priority, plot, and dependency order.  
R13.02.04 — The system SHALL provide a weekly Job Queue view — all Jobs due within the next 7 days across selected farms — as the primary operational planning screen.  
R13.02.05 — Overdue unassigned Jobs SHALL be highlighted prominently in the Job Queue.  
R13.02.06 — The Job Queue SHALL display the required Role for each Job to assist allocation decisions.

### R13.03 — Job Allocation
R13.03.01 — A Dispatcher SHALL be able to assign any Job in Generated state to a Farm Worker.  
R13.03.02 — The system SHALL only display Farm Workers with the required Role as valid assignment options for a given Job.  
R13.03.02a — Where a Job type has a required CompetencyType defined, the system SHALL only display Farm Workers who hold a current, valid WorkerCompetencyRecord for that competency. Workers with expired or absent competency records SHALL be excluded from the valid assignment list and SHALL NOT be assignable to that Job type.  
R13.03.03 — A Job MAY be assigned to multiple Farm Workers for collaborative tasks.  
R13.03.04 — Job assignment SHALL trigger a notification to the assigned worker via their configured notification method. Notification method SHALL be configurable per Farm Worker and SHALL support as minimum: in-app notification, SMS, and WhatsApp. A Farm Worker with no configured notification method SHALL receive in-app notification only.  
R13.03.05 — A Dispatcher SHALL be able to reassign a Job from one worker to another at any time before Completion.

### R13.04 — Job Execution and Completion
R13.04.01 — A Farm Worker or Dispatcher SHALL be able to mark a Job as In Progress.  
R13.04.02 — A Farm Worker or Dispatcher SHALL be able to record Job completion including: completion date, actual duration, notes, and evidence records.  
R13.04.03 — Job completion SHALL trigger any defined state transitions on the target Plot or Crop Plan.  
R13.04.04 — Job completion SHALL trigger generation of any defined successor Jobs.  
R13.04.05 — A Dispatcher SHALL be able to verify or reject a completed Job. Rejection SHALL require a mandatory reason and SHALL return the Job to Assigned state.

### R13.05 — Farm Worker Management
R13.05.01 — The system SHALL maintain a Farm Worker record for every person who executes Jobs including family members, permanent staff, and casual labour.  
R13.05.02 — A Farm Worker record SHALL include: name, employment type, assigned Roles, associated farms, day rate (for casual workers), preferred notification method, and active status.  
R13.05.03 — A Farm Worker SHALL NOT require a system user account — they may exist as a worker record only for allocation and cost tracking purposes.  
R13.05.04 — Where a Farm Worker also has a system user account, the records SHALL be linked.  
R13.05.05 — Casual worker labour costs SHALL be automatically calculated as days worked × day rate and attributed to the relevant Crop Plan as an actual cost.  
R13.05.06 — Labour cost attribution SHALL feed into actual vs nominal profitability variance reporting.

### R13.06 — Photo Evidence Workflow
R13.06.01 — The system SHALL support attachment of photographic evidence to any Job record.  
R13.06.02 — Evidence SHALL be classifiable by stage: Before / During / After.  
R13.06.03 — Photo evidence SHALL record: image, capture timestamp, GPS coordinates of capture, and submitting user.  
R13.06.04 — A Dispatcher SHALL be able to attach evidence on behalf of a Farm Worker who does not have system access.  
R13.06.05 — Photo evidence SHALL be permanently retained as part of the Job audit trail.  
R13.06.06 — The system SHALL be designed to accommodate future direct photo submission by workers via an external channel (e.g. WhatsApp Business API) without structural data model change.  
R13.06.07 — Whether photo evidence is required for Job verification SHALL be configurable per Job type. Where a Job type is configured to require photo evidence, the system SHALL prevent the Job from being set to Verified without at least one After stage evidence record.

---

## Domain 14 — Water Management

### Overview
Water management in CropMan is built on four components: (1) a Crop Water Requirement schedule embedded in the Blueprint, (2) recorded rainfall adjusted for field effectiveness, (3) manual soil moisture probe readings at plot level, and (4) an irrigation scheduling calculation that combines these inputs to generate irrigation Jobs. Phase 1 establishes the complete data model and basic scheduling logic. Advanced capabilities — automated IoT sensor feeds and live weather forecast API integration — are deferred to Phase 2 but SHALL be accommodated by the Phase 1 architecture without structural rework.

### R14.01 — Crop Water Requirement Schedule
R14.01.01 — Every Agronomy Blueprint SHALL include a Crop Water Requirement (CWR) schedule defining daily water demand (mm/day) by crop growth stage.  
R14.01.02 — Growth stages for CWR purposes SHALL be defined per crop type and SHALL include as minimum: Seedling, Vegetative, Flowering, Fruiting, Maturation.  
R14.01.03 — CWR values SHALL be stored in mm/day. The system SHALL display both mm/day and the equivalent L/m²/day to the user (1 mm/day = 1 L/m²/day).  
R14.01.04 — The system SHALL derive the current growth stage of an active Crop Plan from its planting date and Blueprint growth stage schedule, and SHALL use this to select the applicable CWR value for scheduling calculations.  
R14.01.05 — CWR values in a Blueprint SHALL be editable by users with Crop Agronomist or Blueprint Moderator role.

### R14.02 — Rainfall Effectiveness
R14.02.01 — The system SHALL apply a configurable rainfall effectiveness factor per Field to convert recorded gross rainfall into effective rainfall available to crops.  
R14.02.02 — The effectiveness factor SHALL be expressed as a percentage (0–100%) and SHALL default to 80%. It SHALL be adjustable per Field by authorised users to reflect local soil and slope conditions.  
R14.02.03 — Effective rainfall (mm) SHALL be calculated as: gross rainfall × effectiveness factor.  
R14.02.04 — The system SHALL accumulate effective rainfall totals per Field over any user-specified period for use in irrigation deficit calculations.  
*Note: Lateritic clay soils with high slope (as at Bagnan) typically have lower effectiveness factors due to runoff. The default of 80% is conservative and should be calibrated per field.*

### R14.03 — Soil Moisture Recording
R14.03.01 — The system SHALL support manual entry of soil moisture probe readings at Plot level.  
R14.03.02 — A soil moisture reading SHALL record: plot identifier, measurement depth (cm), moisture percentage (%), reading timestamp, and recording user.  
R14.03.03 — Multiple readings per plot per day SHALL be supported.  
R14.03.04 — Soil moisture readings SHALL be displayable as a time-series chart per plot.  
R14.03.05 — The system SHALL support recording of field capacity and permanent wilting point values per plot soil type as reference thresholds for irrigation trigger calculations.  
R14.03.06 — The data model and API SHALL be designed to accept automated sensor readings in a future phase. Manual and automated readings SHALL share the same data structure, differentiated by a source type field (Manual / Sensor). This capability SHALL NOT require structural database change when activated.

### R14.04 — Irrigation Scheduling
R14.04.01 — The system SHALL calculate an irrigation deficit per active Crop Plan per Plot as:  
```
Irrigation Deficit (mm) = Cumulative CWR − Cumulative Effective Rainfall − Available Soil Moisture Buffer
```
R14.04.02 — Where irrigation deficit exceeds a configurable threshold, the system SHALL generate an Irrigation Job against the relevant Plot and Crop Plan.  
R14.04.03 — The irrigation deficit threshold SHALL be configurable per crop type, defaulting to 20mm.  
R14.04.04 — The system SHALL support a Crop Vigour modifier — a manual operator assessment on a scale of 1 (stressed/wilting) to 5 (lush/vigorous) recorded at the time of a field observation. A vigour score of 1 or 2 SHALL escalate the irrigation Job priority to Urgent regardless of calculated deficit.  
R14.04.05 — The system SHALL display a water balance summary per active Crop Plan showing: cumulative CWR to date, cumulative effective rainfall to date, latest soil moisture reading, calculated deficit, and recommended irrigation volume.  
R14.04.06 — Recommended irrigation volume SHALL be expressed in both mm and litres (calculated from plot area: litres = mm × plot area m²).  
R14.04.07 — All irrigation scheduling calculations SHALL be traceable — the system SHALL display the input values used in each calculation on request.  
*Note: 15-day weather forecast feed integration for predictive irrigation scheduling is a Phase 2 capability. The scheduling engine SHALL be designed to accept forecast rainfall as an additional input without architectural change when activated.*

---

## Domain 15 — Worker Competency and Training

### Overview
Certain farm operations — particularly chemical spraying, tractor operation, and other potentially hazardous activities — require that the allocated Farm Worker holds a verified competency before being assigned. This domain defines how competency types are managed, how assessments are recorded, and how the Job Queue enforces competency checks at allocation time. A designated Training Officer role is responsible for conducting and certifying assessments. This domain is distinct from system RBAC (Domain 11) — RBAC controls application access, competency controls field qualification.

### R15.01 — Competency Type Management
R15.01.01 — The system SHALL maintain a register of CompetencyTypes (DE26) defining the operational qualifications required for specific Job types.  
R15.01.02 — A CompetencyType SHALL include: name, description, whether expiry applies, and renewal period in days where applicable.  
R15.01.03 — CompetencyTypes SHALL be manageable by users with Training Officer or System Administrator role.  
R15.01.04 — New CompetencyTypes SHALL be addable without system modification.  
R15.01.05 — Phase 1 CompetencyTypes SHALL include as minimum: Chemical Spraying, Tractor Operation, Harvest Handling.  
R15.01.06 — A Job type MAY have zero or one required CompetencyType. Where a required CompetencyType is defined, it SHALL be enforced at Job allocation time.

### R15.02 — Worker Competency Assessment Recording
R15.02.01 — The system SHALL support recording of WorkerCompetencyRecords (DE27) against Farm Workers.  
R15.02.02 — A WorkerCompetencyRecord SHALL include: farm worker, competency type, assessment date, pass/fail result, certifying Training Officer, expiry date (where applicable), and optional notes.  
R15.02.03 — Only users holding the Training Officer role SHALL be able to create or modify WorkerCompetencyRecords.  
R15.02.04 — A Farm Worker MAY hold competency records for multiple CompetencyTypes.  
R15.02.05 — A failed assessment SHALL be recorded permanently. A worker who fails may be reassessed — a new record is created for the subsequent attempt. Failed records are never deleted.  
R15.02.06 — All WorkerCompetencyRecords SHALL be retained permanently for audit purposes.

### R15.03 — Competency Validity and Expiry
R15.03.01 — A WorkerCompetencyRecord is considered valid where: the result is Pass AND (expiry_date IS NULL OR expiry_date > current date).  
R15.03.02 — Where a CompetencyType has expiry enabled, the system SHALL generate an alert to the Training Officer and the Farm Owner when a worker's competency is within 30 days of expiry.  
R15.03.03 — The 30-day alert threshold SHALL be a configurable SystemConfig value.  
R15.03.04 — An expired competency SHALL automatically become invalid for Job allocation purposes without requiring manual intervention.  
R15.03.05 — The system SHALL display a competency summary per Farm Worker showing all held competencies, their status (Valid / Expired / Failed), and expiry dates where applicable.

### R15.04 — Competency Reporting
R15.04.01 — The system SHALL provide a competency coverage report showing, for each active CompetencyType, which Farm Workers are currently qualified.  
R15.04.02 — The report SHALL highlight gaps — Job types that have no currently qualified workers available.  
R15.04.03 — Competency records SHALL be visible to Dispatchers during Job allocation to inform deployment decisions.

---

## Non-Functional Requirements

### NFR01 — Offline Capability
Phase 1 of CropMan SHALL be an online-only application. Offline capability is deferred to Phase 2. The application architecture SHALL be designed from the outset to accommodate offline sync in Phase 2 without structural rework — specifically, the data model SHALL support conflict resolution and sync timestamps from Phase 1.

### NFR02 — Intelligent Yield Validation
The system SHALL validate recorded harvest yields against statistically expected ranges for the crop type, plot size, season, and agronomic inputs applied. Where a recorded yield falls outside normal ranges, the system SHALL prompt the user to confirm or provide an explanation. Expected ranges SHALL be derived from accumulated historical data and from published agronomic benchmarks initially.

### NFR03 — Multilingual Support
The system SHALL support multiple languages via a semantic concept-to-text mapping architecture. All user-facing text, labels, prompts, and agronomic terminology SHALL be rendered in the user's preferred language. Phase 1 SHALL support English and Visayan. Tagalog, Mandayan, and additional languages SHALL be addable without architectural change. No hardcoded text strings SHALL appear in the application UI layer.

### NFR04 — Location Reference Standard
Farm, Field, and Plot locations SHALL be recorded using Google Plus Codes as the primary human-facing location identifier. The system SHALL store underlying WGS84 latitude/longitude coordinates derived from the Plus Code. Plus Codes SHALL be validated on entry. Field and Plot boundaries SHALL be stored as GeoJSON polygons where available, with a Plus Code centrepoint as minimum requirement.

### NFR05 — Agrochemical Data Disclaimer
The system SHALL clearly display the source, version date, and known limitations of agrochemical registration data at the point of use. A non-liability disclaimer SHALL be presented and acknowledged by users before accessing treatment recommendations. The disclaimer SHALL note that registration status may have changed since the data was last updated and that users should verify with the DA before making final treatment decisions.

### NFR06 — Environmental Risk Correlation
The system SHALL correlate recorded weather events with pest and disease pressure observations over time at plot level. Where sufficient historical data exists, the system SHALL generate proactive risk alerts based on weather patterns and known plot risk factors.

### NFR07 — Data Integrity
The system SHALL enforce data completeness and validation at point of entry. Incomplete or implausible data SHALL be rejected or flagged before saving. The system SHALL never silently accept data that fails validation. Data integrity is a mission-critical requirement given the evidence and education purpose of the system (S06).

### NFR08 — Cross-Platform Availability
The application SHALL be available on Android and iOS mobile devices and as a web application from a desktop browser. All platforms SHALL share a single backend API. No platform SHALL have functionality unavailable on other platforms except where hardware capability dictates (e.g. GPS capture on mobile).

### NFR09 — Performance
The system SHALL return query results and load screens within 3 seconds on a standard mobile data connection. The Treatment Decision Support query SHALL return results within 2 seconds.

### NFR10 — Security
The system SHALL require authenticated access for all data operations. Authentication SHALL use industry-standard mechanisms. Farmer data SHALL be isolated — a Farmer SHALL NOT be able to access another Farmer's data through any application pathway.

---

## Constraints

### C01 — Backend Technology
The system backend SHALL be built on SQL Server with business logic implemented via stored procedures and exposed via a REST API. This is a fixed constraint reflecting existing infrastructure and expertise.

### C02 — Frontend Technology
The frontend SHALL be built using React Native with Expo to deliver cross-platform support from a single codebase. This is a fixed constraint.

### C03 — Phase 1 Scope
Phase 1 delivery SHALL be a single-tenant implementation for Terry's farming operation. Multi-tenant architecture SHALL be in place but not activated. Phase 1 farms are Bagnan (3 fields) and Menzi (1 field, expansion anticipated), Davao Oriental, Philippines. Phase 1 is expected to cover approximately 20 plots.

### C04 — Phase 1 Crop List
Phase 1 SHALL support as minimum: Lakatan Banana, Papaya, Alugbati, Ampalaya, String Beans, Camote, Sweet Corn, Eggplant, Peanuts, Okra, Melon.

### C05 — Budget
The system SHALL be buildable without commercial licensing costs for core infrastructure. Open source and free tier services SHALL be preferred where quality is not compromised.

### C06 — Regulatory Compliance
The system SHALL comply with the Philippine Data Privacy Act (Republic Act 10173). Agrochemical data SHALL reference LRAP registration standards. All disclaimers required by law or professional practice SHALL be implemented.

---

## Closed Decisions

All open questions from elicitation sessions 1 and 2 are resolved and closed. This table is retained for traceability.

| Ref | Decision | Affects |
|---|---|---|
| CD01 | Phase 1 is online-only. Offline capability deferred to Phase 2. Architecture must support Phase 2 offline sync without structural rework. | NFR01 |
| CD02 | Phase 1 plot count approximately 20. Plot area recorded in square metres as a whole integer. Hectares derived for display. Plot sizes range from tens to thousands of m²; some may exceed 10,000 m². | R01.03.04, C03 |
| CD03 | LRAP 2022 dataset remains the baseline. DA release status of a more recent dataset is unknown — to be reviewed when a newer dataset becomes available. | R09.01 |
| CD04 | Quality grade scale is numerical 1–5 (1 = highest/premium, 5 = lowest/reject), configurable per crop type. Convention consistent with DA and market grading practice. | R05.02 |
| CD05 | Resistance risk warning threshold is configurable per active ingredient — not a single system-wide value. | R09.02.05 |
| CD06 | The designated agronomic advisor for Seed Blueprint review is a system configuration value. Any user with Moderator status may be assigned. Not hardcoded. | R02.04.03 |
| CD07 | Job generation lead time is a configurable system-level value, defaulting to 7 days. | R13.01.01 |
| CD08 | BoomBoom has a system user account in Phase 1 with Harvester role. The Harvester role UI SHALL be designed for limited-literacy users. | R11.02.01, R11.02.02, UP03 |
| CD09 | Job assignment notifications are configurable per Farm Worker. Supported methods: in-app, SMS, WhatsApp. Default: in-app only. | R13.03.04, R13.05.02 |
| CD10 | Photo evidence requirement for Job verification is configurable per Job type. | R13.06.07 |
| CD11 | CWR displayed in both mm/day and L/m²/day. mm stored internally. | R14.01.03 |
| CD12 | Soil moisture recording is manual probe entry in Phase 1. Data model designed for automated sensor feeds in Phase 2 without structural change. | R14.03.06 |
| CD13 | 15-day weather forecast API integration deferred to Phase 2. Phase 1 uses recorded rainfall only. Scheduling engine designed to accept forecast data without architectural change. | R14.04.07 |
| CD14 | Competency assessments recorded as simple pass/fail per competency type. No numeric scoring in Phase 1. | R15.02.02 |
| CD15 | Competency expiry depends on competency type — some permanent, some require renewal. Renewal period configurable per CompetencyType. | R15.01.02, R15.03.01 |
| CD16 | Competency certification is the responsibility of a designated Training Officer role. Neither Terry alone nor any Dispatcher can certify — a named Training Officer must do so. | R15.02.03, R11.02 |

---

## Requirements Status Summary

| Domain | Requirement Range | Count | Status |
|---|---|---|---|
| Domain 1 — Master Data | R01.01.01–R01.07.07 | 36 | Draft |
| Domain 2 — Knowledge Base | R02.01.01–R02.04.03 | 20 | Draft |
| Domain 3 — Crop Planning | R03.01.01–R03.04.03 | 13 | Draft |
| Domain 4 — Operational Monitoring | R04.01.01–R04.04.03 | 13 | Draft |
| Domain 5 — Harvest and Outcomes | R05.01.01–R05.03.04 | 12 | Draft |
| Domain 6 — Financial Management | R06.01.01–R06.04.03 | 14 | Draft |
| Domain 7 — Reporting and Intelligence | R07.01.01–R07.04.02 | 13 | Draft |
| Domain 8 — User Management | R08.01.01–R08.03.04 | 11 | Draft |
| Domain 9 — Agrochemical Knowledge Base | R09.01.01–R09.03.03 | 14 | Draft |
| Domain 10 — Weather and Environmental | R10.01.01–R10.03.02 | 7 | Draft |
| Domain 11 — Role Based Access Control | R11.01.01–R11.04.03 | 17 | Draft |
| Domain 12 — State Machine | R12.01.01–R12.05.03 | 16 | Draft |
| Domain 13 — Job Queue and Workflow | R13.01.01–R13.06.07 | 32 | Draft |
| Domain 14 — Water Management | R14.01.01–R14.04.07 | 22 | Draft |
| Domain 15 — Worker Competency and Training | R15.01.01–R15.04.03 | 18 | Draft |
| Non-Functional Requirements | NFR01–NFR10 | 10 | Draft |
| Constraints | C01–C06 | 6 | Draft |

**Total functional requirement statements:** ~270  
**Total non-functional requirements:** 10  
**Total constraints:** 6  
**Total domain entities:** DE01–DE27  
**Total user personas:** UP01–UP04  
**Total scope decisions:** S01–S08 (in scope-and-vision.md)  
**Closed decisions:** CD01–CD16  
**Open questions:** None  
**Status:** Active — Post-baseline amendment  
**Next milestone:** Schema update — CompetencyType and WorkerCompetencyRecord tables  

---

*End of Requirements Specification v1.1*  
*Commit message: `docs: requirements v1.1 — Domain 15 Worker Competency and Training, DE26-DE27, Training Officer role, CD14-CD16`*
