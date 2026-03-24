# CropMan — Requirements Specification
**Version:** 0.1 (First Baseline)  
**Date:** 2026-03-23  
**Author:** Terry (Project Owner)  
**Status:** Draft — Under Active Elicitation  
**Repository:** CropMan  
**Document Path:** /docs/requirements/requirements-specification.md  

---

## Document Control

| Version | Date | Author | Changes |
|---|---|---|---|
| 0.1 | 2026-03-23 | Terry | Initial baseline from requirements elicitation session 1 |

---

## 1. Introduction

### 1.1 Purpose
This document records the agreed functional and non-functional requirements for CropMan — a cross-platform crop management and agronomy planning application. It is a living document. All changes shall be version controlled via Git with descriptive commit messages.

### 1.2 Scope Reference
This document is governed by scope decisions S01–S06 and vision statement V01, recorded in `/docs/decisions/scope-and-vision.md`. All requirements in this document shall be consistent with those decisions.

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
Domain Entity Definitions are prefixed DE.  
Scope Decisions are prefixed S.  
Vision Statement is prefixed V.  
User Personas are prefixed UP.

---

## 2. Vision Statement

### V01 — CropMan Vision
To provide farmers with an accessible, intelligent agronomy planning and monitoring tool that improves crop quality, reduces waste, and delivers continuity of supply — ultimately improving returns for growers and reducing food costs for consumers.

The system shall be designed to serve a single farming operation initially, with a clear pathway to cooperative, regional, and national scale.

---

## 3. Domain Entity Definitions

Domain Entities are the core concepts the system manages. They are not requirements — they are the vocabulary of the system. All requirements are expressed in terms of these entities.

### DE01 — Agronomy Blueprint
A reusable, parameterisable crop knowledge template capturing the full sequence of activities, inputs, timings, and expected outcomes for a given crop under given conditions. A Blueprint represents accumulated agronomic knowledge. It is not tied to any specific plot, date, or farmer. It may be created from scratch, derived from historical Crop Plan data, or imported from external knowledge sources. It is the *recipe*, not the *meal*. Many valid Blueprints may exist for the same crop, representing different agronomic approaches.

### DE02 — Crop Plan
A Blueprint instantiated against a specific Plot, with specific start and end dates, specific resource allocations, and specific targets. A Crop Plan is a live operational document — it can be monitored, deviated from, and completed. At completion it becomes historical data that can inform future Blueprints.

Relationship: `Blueprint + Plot + Parameters = Crop Plan`  
Learning loop: `Crop Plan + Outcomes = History → Better Blueprint`

### DE03 — Farm
A named land holding belonging to a Farmer, with a unique identifier. A Farm contains one or more Plots. A Farm has a location, elevation, and general attributes.

### DE04 — Plot
A fixed, uniquely identified area of land within a Farm. A Plot's physical boundary does not change once defined. It is the atomic unit of soil data, water access recording, and historical performance tracking. A Plot may be fully or partially allocated to one or more simultaneous Crop Plans via Plot Allocations. Plots are identified by a Farm code prefix followed by a plot number — for example B1, B2, M1.

### DE05 — Plot Allocation
The assignment of a specific Plot, or defined portion of a Plot, to a specific Crop Plan for a defined period. A Plot Allocation records what portion of the plot is being used, the start date, and the expected end date. It is the junction entity between the physical world (Plot) and the planning world (Crop Plan). Enables intercropping — multiple simultaneous Crop Plans on one Plot.

### DE06 — Plot Risk Profile
A recorded set of known biological, environmental, or physical risk factors specific to a Plot. Risk factors persist across seasons and inform Blueprint selection and agronomic intervention scheduling. Examples: BBTV/Aphid pressure, waterlogging risk, erosion vulnerability, wind exposure, topographical features that amplify pest pressure.

### DE07 — Field Monitor
A trained individual — potentially an agricultural student, cooperative officer, or extension worker — who assists participating Farmers with data entry, validates observations, and ensures data completeness and quality. A Field Monitor does not own the data — the Farmer does. The Field Monitor is accountable for entry accuracy.

### DE08 — Seed Knowledge Base
The initial set of Agronomy Blueprints pre-populated into the system prior to first use. Authored from published agronomic sources and reviewed and approved by designated Moderators before being marked Active. All Seed Blueprints shall be clearly marked "Draft — Pending Field Validation" until confirmed by at least one complete crop cycle.

### DE09 — Blueprint Moderator
A user granted authority to review, edit, approve, or deprecate Agronomy Blueprints. Moderator status may be granted by a Cooperative Administrator based on demonstrated data quality scores, professional credentials, or institutional affiliation (e.g. DA, DORSU Faculty of Agriculture). The relationship between Moderators and Blueprints is many-to-many.

### DE10 — Data Quality Score
A calculated metric assigned to each Grower reflecting the accuracy, completeness, and statistical plausibility of their historical data entries. Used to identify candidates for elevation to Moderator status and to weight data contributions in cross-farm analysis.

### DE11 — Blueprint Lifecycle
The defined progression of states through which a Blueprint passes:
```
Draft → Under Review → Active → Superseded → Archived
```
A Draft Blueprint may be incomplete. It becomes Active only when approved by at least one Moderator. An Active Blueprint may be improved — creating a new Draft version — without removing the current Active version from use. All previous versions are retained for traceability. All Blueprint changes are attributed to a named Moderator and timestamped.

### DE12 — Agrochemical Knowledge Base
A structured relational dataset recording: registered active ingredients, commercial brand products containing those ingredients, registered crop/pest/disease combinations, application rates and methods, pre-harvest intervals (PHI), and re-entry intervals. Sourced initially from Terry's cleaned LRAP dataset (2022 baseline). Subject to periodic review and update by Moderators.

### DE13 — Treatment Decision Support
A query capability that, given an identified or suspected pest, disease, or stress condition on a specific crop, returns a ranked list of registered treatment options — active ingredients first, then commercial brands containing those ingredients — filtered by crop registration status. Flags PHI conflicts with the current Crop Plan harvest date and resistance risk based on recent application history on that plot.

### DE14 — Input Price List
A maintained list of agronomic inputs — fertilisers, chemicals, seeds, labour rates — with a standard unit price per input. Used to calculate nominal input costs for a Crop Plan based on recommended application rates and plot area. Prices are editable by authorised users.

### DE15 — Nominal Profitability Model
A calculated estimate of crop plan profitability based on standard input costs from the Price List, application rates, plot area, expected yield, and expected market price. Exportable as a spreadsheet allowing users to override unit costs and prices to model their actual conditions. Clearly labelled as an estimate, not an accounting record.

### DE16 — Sales Transaction
A recorded produce sale against a completed or active Crop Plan — recording buyer name, quantity, unit price, and date. Feeds actual revenue into the profitability model.

### DE17 — Market Price Reference
A maintained reference list of typical farm-gate prices per crop per unit. Updated periodically by authorised users. Used as the default revenue assumption in nominal profitability calculations. Growers may override with their actual achieved prices.

---

## 4. Domain 1 — Master Data

### R01.01 — Farmer
R01.01.01 — The system SHALL maintain a record for each registered Farmer including: full name, contact details, preferred language, farm locations, and role assignments.  
R01.01.02 — Each Farmer SHALL have a unique system identifier.  
R01.01.03 — A Farmer SHALL be associated with one or more Farms.

### R01.02 — Farm
R01.02.01 — The system SHALL maintain a record for each Farm including: name, unique code abbreviation, primary location, elevation above sea level, general soil description, and owning Farmer.  
R01.02.02 — Farm location SHALL be recorded as a Google Plus Code with derived WGS84 latitude/longitude coordinates stored by the system.  
R01.02.03 — Farm elevation SHALL be recorded in metres above sea level.  
R01.02.04 — A Farm SHALL contain one or more Plots.  
R01.02.05 — Farm codes SHALL be unique across the system to support future multi-tenant operation.

### R01.03 — Plot
R01.03.01 — The system SHALL maintain a record for each Plot including: plot identifier, parent Farm, area, location, elevation, slope classification, aspect, water access, soil type, soil analysis data, and current status.  
R01.03.02 — Plot identifier SHALL follow the convention: Farm code + sequential number (e.g. B1, B2, M1).  
R01.03.03 — Plot location SHALL be recorded as a Google Plus Code centrepoint minimum. A GeoJSON polygon boundary SHALL be supported and is strongly recommended.  
R01.03.04 — Plot area SHALL be recorded in hectares to four decimal places.  
R01.03.05 — Plot slope SHALL be recorded as one of: Flat / Gentle / Moderate / Steep / Very Steep.  
R01.03.06 — Plot aspect SHALL record the compass direction of the prevailing downslope face.  
R01.03.07 — Water access SHALL be recorded as one of: Irrigated / Seasonal / Rainfall Only / None.  
R01.03.08 — Soil type SHALL be recorded using a standard classification (e.g. Sandy Loam, Clay Loam, Silty Clay).  
R01.03.09 — Soil analysis data SHALL be recordable per plot including: pH, nitrogen, phosphorus, potassium, organic matter percentage, and date of analysis.  
R01.03.10 — A Plot's physical boundary SHALL NOT be altered once Crop Plan history exists against it. Subdivision or expansion SHALL create new Plot records.  
R01.03.11 — Plot elevation SHALL be recorded in metres above sea level.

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

---

## 5. Domain 2 — Knowledge Base (Blueprints)

### R02.01 — Blueprint Management
R02.01.01 — The system SHALL support creation, editing, versioning, and archiving of Agronomy Blueprints.  
R02.01.02 — A Blueprint SHALL be associated with one crop type and one or more applicable growing conditions.  
R02.01.03 — Multiple Blueprints SHALL be supported for the same crop type representing different agronomic approaches (e.g. conventional, low-input, regenerative).  
R02.01.04 — A Blueprint SHALL contain as minimum: crop type, target growing conditions, activity schedule, input schedule, pest and disease monitoring schedule, expected yield range, and quality indicators.  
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
R02.04.03 — Seed Blueprint content SHALL be sourced from published agronomic references and reviewed by the Farm Owner and designated agronomic advisor before promotion to Active.

---

## 6. Domain 3 — Crop Planning

### R03.01 — Crop Plan Creation
R03.01.01 — The system SHALL enable creation of a Crop Plan by selecting: an Active Blueprint, one or more Plot Allocations, a planned start date, and a target harvest date.  
R03.01.02 — On creation, the system SHALL generate a full activity schedule by applying Blueprint relative timings to the planned start date.  
R03.01.03 — The system SHALL warn the user if planned Plot Allocations conflict with existing active Crop Plans on the same plots.  
R03.01.04 — A Crop Plan SHALL display its nominal profitability estimate at creation time based on DE15.  
R03.01.05 — A Crop Plan SHALL be editable after creation by authorised users. All edits SHALL be logged.

### R03.02 — Plot Allocation
R03.02.01 — A Crop Plan SHALL support allocation to one or more Plots.  
R03.02.02 — A Plot SHALL support simultaneous allocation to more than one Crop Plan to enable intercropping.  
R03.02.03 — A Plot Allocation SHALL record: plot, portion of plot used (percentage or area), start date, and expected end date.  
R03.02.04 — The system SHALL display a visual plot utilisation calendar showing all active and planned allocations per plot.

### R03.03 — Succession Planning
R03.03.01 — The system SHALL support succession planting — multiple staggered Crop Plans for the same crop across different plots or time periods.  
R03.03.02 — The system SHALL display a supply continuity calendar showing projected harvest periods across all active Crop Plans.  
R03.03.03 — The system SHALL identify and highlight supply gaps — periods where no harvest is projected for a given crop.  
R03.03.04 — The system SHALL enable what-if planning — allowing a user to model the effect of adding or adjusting a Crop Plan on the supply continuity calendar before committing.

### R03.04 — Crop Plan History
R03.04.01 — Completed Crop Plans SHALL be retained permanently as historical records.  
R03.04.02 — Historical Crop Plans SHALL be available as a reference source when creating new Blueprints or new Crop Plans.  
R03.04.03 — The system SHALL display crop history per plot showing all previous Crop Plans, outcomes, and interventions.

---

## 7. Domain 4 — Operational Monitoring

### R04.01 — Activity and Intervention Recording
R04.01.01 — The system SHALL enable recording of planned and unplanned activities against an active Crop Plan including: activity type, date, plot, inputs used, quantity, application method, operator, and notes.  
R04.01.02 — The system SHALL differentiate between planned activities (from the Blueprint schedule) and unplanned interventions (reactive responses).  
R04.01.03 — The ratio of planned to unplanned interventions SHALL be trackable as a metric of proactive agronomy performance.  
R04.01.04 — Overdue planned activities SHALL be surfaced prominently on the user dashboard.

### R04.02 — Pest and Disease Recording
R04.02.01 — The system SHALL enable recording of pest and disease observations against a Plot including: date, observed pest or disease, severity rating, affected area, and recording user.  
R04.02.02 — Pest and disease observations SHALL be linkable to the Treatment Decision Support workflow (DE13).  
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

## 8. Domain 5 — Harvest and Outcomes

### R05.01 — Harvest Recording
R05.01.01 — The system SHALL enable recording of harvest events against a Crop Plan including: date, plot, quantity harvested by unit, quality grade, and recording user.  
R05.01.02 — Multiple harvest events SHALL be supported per Crop Plan to accommodate crops with extended or staggered harvest periods.  
R05.01.03 — Recorded harvest yield SHALL be validated against the statistically expected range for the crop type, plot size, and agronomic inputs applied.  
R05.01.04 — Where a recorded yield falls outside expected ranges, the system SHALL prompt the user to confirm or provide an explanation before saving.  
R05.01.05 — Expected yield ranges SHALL be derived from historical data where available and from published agronomic benchmarks initially.

### R05.02 — Quality Recording
R05.02.01 — Each harvest event SHALL support a quality grade recording using a defined scale.  
R05.02.02 — Quality grade definitions SHALL be configurable per crop type.  
R05.02.03 — Quality trends per plot and per Blueprint SHALL be reportable over time.

### R05.03 — Crop Plan Completion and Scoring
R05.03.01 — A Crop Plan SHALL be closeable as Completed once all harvest events are recorded.  
R05.03.02 — On completion, the system SHALL calculate: actual yield vs planned yield variance, actual input cost vs nominal cost variance, actual revenue vs projected revenue variance, and overall plan performance score.  
R05.03.03 — Completed Crop Plan scores SHALL feed into the Blueprint improvement feedback loop.  
R05.03.04 — Completed Crop Plan data SHALL contribute to the Grower's Data Quality Score (DE10).

---

## 9. Domain 6 — Financial Management

### R06.01 — Input Cost Tracking
R06.01.01 — The system SHALL maintain an Input Price List (DE14) of agronomic inputs with standard unit prices.  
R06.01.02 — Input prices SHALL be editable by authorised users.  
R06.01.03 — The system SHALL calculate nominal input costs for each Crop Plan based on Blueprint-recommended application rates, plot area, and Input Price List prices.  
R06.01.04 — Actual input costs MAY be recorded against Crop Plan activities to enable actual vs nominal variance reporting.

### R06.02 — Revenue Tracking
R06.02.01 — The system SHALL maintain a Market Price Reference (DE17) of typical farm-gate prices per crop.  
R06.02.02 — Market prices SHALL be updatable by authorised users.  
R06.02.03 — Sales Transactions (DE16) SHALL be recordable against completed or active Crop Plans.  
R06.02.04 — Recorded Sales Transactions SHALL feed actual revenue figures into profitability reporting.

### R06.03 — Profitability Reporting
R06.03.01 — The system SHALL calculate and display nominal profitability per Crop Plan as: projected revenue minus nominal input costs.  
R06.03.02 — Where actual data is available, actual profitability SHALL be calculated and displayed alongside nominal profitability.  
R06.03.03 — Profitability SHALL be reportable per plot, per crop type, per farm, and per season.  
R06.03.04 — Profitability reports SHALL be exportable as spreadsheets with user-editable cost and price assumptions.  
R06.03.05 — All profitability figures SHALL be clearly labelled as estimates based on standard prices unless actual transaction data has been recorded.

### R06.04 — Cash Flow Forecasting
R06.04.01 — The system SHALL generate a forward cash flow forecast based on active and planned Crop Plans, projected harvest dates, expected yields, and Market Price Reference data.  
R06.04.02 — The cash flow forecast SHALL support what-if scenario modelling — allowing a user to adjust planned crop areas, harvest dates, or prices and immediately see the impact on projected cash flow.  
R06.04.03 — Cash flow forecasts SHALL be displayable as a timeline view and exportable as a spreadsheet.

---

## 10. Domain 7 — Reporting and Intelligence

### R07.01 — Supply Continuity Calendar
R07.01.01 — The system SHALL display a visual supply continuity calendar showing projected harvest periods for all crops across all active Crop Plans.  
R07.01.02 — The calendar SHALL highlight supply gaps — periods where no harvest is projected for a given crop.  
R07.01.03 — The calendar SHALL support filtering by crop type, farm, and plot.  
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

## 11. Domain 8 — User Management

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
R08.02.04 — The system SHALL comply with the Philippine Data Privacy Act.

### R08.03 — Data Quality Scoring
R08.03.01 — The system SHALL maintain a Data Quality Score for each Grower.  
R08.03.02 — The score SHALL be calculated from: data completeness, yield plausibility, input recording consistency, and harvest recording frequency.  
R08.03.03 — Data Quality Scores SHALL be visible to Cooperative Administrators.  
R08.03.04 — Data Quality Scores SHALL be usable as a criterion for Moderator elevation.

---

## 12. Domain 9 — Agrochemical Knowledge Base

### R09.01 — Agrochemical Data Management
R09.01.01 — The system SHALL maintain a structured Agrochemical Knowledge Base (DE12) sourced from Terry's cleaned LRAP dataset as initial baseline.  
R09.01.02 — The Knowledge Base SHALL record: active ingredient, mode of action, registered crop(s), registered pest(s) and disease(s), commercial brand names, application rate, application method, pre-harvest interval, and re-entry interval.  
R09.01.03 — The Knowledge Base SHALL be updatable by authorised Moderators.  
R09.01.04 — Each Knowledge Base entry SHALL record data source, version date, and last reviewed date.  
R09.01.05 — Known data gaps SHALL be flagged explicitly within the Knowledge Base.

### R09.02 — Treatment Decision Support
R09.02.01 — The system SHALL provide a Treatment Decision Support query (DE13) accessible from a pest or disease observation record.  
R09.02.02 — Given a crop and an identified or suspected pest or disease, the system SHALL return all registered active ingredients and associated commercial brands.  
R09.02.03 — Results SHALL be grouped by active ingredient, displaying all brands containing that ingredient — enabling substitution where a specific brand is unavailable.  
R09.02.04 — The system SHALL flag any recommended treatment where the resulting PHI end date would fall after the Crop Plan's planned harvest date.  
R09.02.05 — The system SHALL display a resistance risk warning where the same active ingredient has been applied to the same plot more than a configurable number of times within a single season.  
R09.02.06 — A non-liability disclaimer SHALL be displayed and acknowledged by the user before Treatment Decision Support results are shown.

### R09.03 — Resistance Management
R09.03.01 — The system SHALL track cumulative active ingredient applications per plot per crop plan.  
R09.03.02 — Where repeat applications of the same mode of action are detected, the system SHALL recommend rotation to an alternative mode of action.  
R09.03.03 — Mode of action classification SHALL be included in the Agrochemical Knowledge Base.

---

## 13. Domain 10 — Weather and Environmental Monitoring

### R10.01 — Weather Recording
R10.01.01 — The system SHALL support manual recording of weather observations at Farm level including: date, rainfall estimate, wind strength, wind direction, temperature estimate, and notable weather events.  
R10.01.02 — Weather observations SHALL be recordable at Plot level where conditions differ significantly within a Farm.  
R10.01.03 — Weather recording SHALL be simple and fast — optimised for entry in the field on a mobile device.

### R10.02 — Environmental Risk Correlation
R10.02.01 — The system SHALL correlate recorded weather events with subsequent pest and disease observations at plot level.  
R10.02.02 — Where a wind event is recorded at a Farm containing plots with known wind-borne pest risk factors, the system SHALL generate a proactive monitoring alert for those plots.  
R10.02.03 — Over time, the system SHALL build a correlation dataset between weather patterns and pest/disease pressure per plot to inform proactive Blueprint scheduling.

### R10.03 — Topographical Attributes
R10.03.01 — Plot topographical attributes — slope, aspect, elevation, wind exposure classification — SHALL be permanent Plot attributes recorded under Domain 1.  
R10.03.02 — Topographical attributes SHALL be used in combination with weather observations to generate plot-specific risk alerts.

---

## 14. Non-Functional Requirements

### NFR01 — Offline Capability
The mobile application SHALL be capable of full data entry and viewing of current Crop Plans in offline mode. Data SHALL sync automatically when connectivity is restored. No data entered offline SHALL be lost due to connectivity failure.  
*Note: If Phase 1 is single-user with reliable connectivity, offline capability MAY be deferred to Phase 2. However the architecture SHALL be designed to accommodate offline sync without structural rework.*

### NFR02 — Intelligent Yield Validation
The system SHALL validate recorded harvest yields against statistically expected ranges for the crop type, plot size, season, and agronomic inputs applied. Where a recorded yield falls outside normal ranges, the system SHALL prompt the user to confirm or provide an explanation. Expected ranges SHALL be derived from accumulated historical data and from published agronomic benchmarks initially.

### NFR03 — Multilingual Support
The system SHALL support multiple languages via a semantic concept-to-text mapping architecture. All user-facing text, labels, prompts, and agronomic terminology SHALL be rendered in the user's preferred language. Phase 1 SHALL support English and Visayan. Tagalog, Mandayan, and additional languages SHALL be addable without architectural change. No hardcoded text strings SHALL appear in the application UI layer.

### NFR04 — Location Reference Standard
Farm and Plot locations SHALL be recorded using Google Plus Codes as the primary human-facing location identifier. The system SHALL store underlying WGS84 latitude/longitude coordinates derived from the Plus Code. Plus Codes SHALL be validated on entry. Plot boundaries SHALL be stored as GeoJSON polygons where available, with a Plus Code centrepoint as minimum requirement.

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

## 15. Constraints

### C01 — Backend Technology
The system backend SHALL be built on SQL Server with business logic implemented via stored procedures and exposed via a REST API. This is a fixed constraint reflecting existing infrastructure and expertise.

### C02 — Frontend Technology
The frontend SHALL be built using React Native with Expo to deliver cross-platform support from a single codebase. This is a fixed constraint.

### C03 — Phase 1 Scope
Phase 1 delivery SHALL be a single-tenant implementation for Terry's farming operation. Multi-tenant architecture SHALL be in place but not activated. Phase 1 farms are Bagnan and Menzi, Davao Oriental, Philippines.

### C04 — Phase 1 Crop List
Phase 1 SHALL support as minimum: Lakatan Banana, Papaya, Alugbati, Ampalaya, String Beans, Camote, Sweet Corn, Eggplant, Peanuts, Okra, Melon.

### C05 — Budget
The system SHALL be buildable without commercial licensing costs for core infrastructure. Open source and free tier services SHALL be preferred where quality is not compromised.

### C06 — Regulatory Compliance
The system SHALL comply with the Philippine Data Privacy Act (Republic Act 10173). Agrochemical data SHALL reference LRAP registration standards. All disclaimers required by law or professional practice SHALL be implemented.

---

## 16. Open Questions

| Ref | Question | Affects |
|---|---|---|
| OQ01 | Is offline capability required for Phase 1 or deferred to Phase 2? | NFR01 |
| OQ02 | What is the exact plot count and size for Menzi farm? | R01.03, C03 |
| OQ03 | Has DA released a more recent LRAP dataset than 2022? | R09.01 |
| OQ04 | What quality grade scale is appropriate for Phase 1 crops? | R05.02 |
| OQ05 | What is the configurable threshold for resistance risk warnings? | R09.02.05 |
| OQ06 | Who is the designated agronomic advisor for Seed Blueprint review? | R02.04 |

---

## 17. Requirements Status Summary

| Domain | Requirements | Status |
|---|---|---|
| Domain 1 — Master Data | R01.01–R01.05 | Draft |
| Domain 2 — Knowledge Base | R02.01–R02.04 | Draft |
| Domain 3 — Crop Planning | R03.01–R03.04 | Draft |
| Domain 4 — Operational Monitoring | R04.01–R04.04 | Draft |
| Domain 5 — Harvest and Outcomes | R05.01–R05.03 | Draft |
| Domain 6 — Financial Management | R06.01–R06.04 | Draft |
| Domain 7 — Reporting and Intelligence | R07.01–R07.04 | Draft |
| Domain 8 — User Management | R08.01–R08.03 | Draft |
| Domain 9 — Agrochemical Knowledge Base | R09.01–R09.03 | Draft |
| Domain 10 — Weather and Environmental | R10.01–R10.03 | Draft |
| Non-Functional Requirements | NFR01–NFR10 | Draft |
| Constraints | C01–C06 | Draft |

**Total requirements statements:** ~120  
**Status:** All Draft — Elicitation in progress  
**Next review:** On completion of elicitation session 1  

---

*End of Requirements Specification v0.1*  
*Commit message: `docs: add requirements specification v0.1 — first baseline from elicitation session 1`*
