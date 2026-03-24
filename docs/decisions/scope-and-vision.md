# CropMan — Scope Decisions & Vision Statement

**Project:** CropMan (Crop Management Application)  
**Repository:** CropMan  
**Document:** scope-and-vision.md  
**Version:** 1.1  
**Date:** 2026-03-24  
**Author:** Terry (Project Owner)  
**Status:** Agreed ✓

---

## Document Control

| Version | Date | Author | Changes |
|---|---|---|---|
| 1.0 | 2026-03-23 | Terry | Initial baseline — S01–S06, V01 |
| 1.1 | 2026-03-24 | Terry | Added S07 (Photo Evidence), S08 (Absentee Farm Owner / OFW Persona) |

---

## Purpose

This document records formally agreed scope decisions and the project vision statement. These are not requirements — they are the foundational decisions that frame and constrain all requirements that follow. Every requirement in the Requirements Specification must be consistent with these decisions.

---

## Scope Decisions

### S01 — Application Purpose
This application is a farming operations tool.  
Any pedagogical or academic use at DORSU is explicitly **out of scope** and will not influence any requirement, design decision, or architectural choice.

### S02 — Retail Shops Are External Entities
The retail shop(s) associated with the farming operation are treated as external entities.  
- No shop management, POS, or retail inventory functionality is in scope.  
- Sales to the shop are transactions like any other customer.  
- The farming business must be free to sell to any buyer.  
- The shop must be free to buy from any supplier.  
- Separation of concerns applies strictly at this business boundary.

### S03 — Multi-Tenant Architecture, Single-Tenant Phase 1
The application shall be **architected for multi-tenant use from day one** — capable of supporting multiple farmers and cooperative members.  
- Phase 1 delivery is single-tenant for Terry's farming operation only.  
- Multi-tenant activation is a Phase 2 concern.

### S04 — Extensibility Toward Cooperative and Government Scale
Requirements shall be framed to support future expansion toward a cooperative-scale, multi-stakeholder platform — potentially including government bodies such as the Department of Agriculture.  
- No requirements for those future stakeholders are captured at this stage.  
- The architecture shall avoid decisions that would make such expansion unnecessarily difficult or expensive.  
- This is a **design for the seam** principle — clean interfaces and abstractions today, pluggable stakeholders tomorrow.

### S05 — Outcome Data Strategy
Phase 1 shall capture structured outcome data for every completed Crop Plan — including yield, quality rating, and financial result — specifically to enable future analytical and learning capabilities.  
- The capture of this data is a Phase 1 requirement.  
- The analysis and cross-farm learning engine is explicitly out of scope until Phase 3.

### S06 — Evidence and Education Purpose
CropMan shall be designed to generate credible, longitudinal, comparative agronomic performance data. A secondary but formally recognised purpose of the system is to provide evidence-based proof that regenerative and soil-building practices deliver measurably better outcomes for smallholder farmers.  
- Data integrity and completeness are therefore mission-critical requirements, not technical preferences.

### S07 — Photo-Evidenced Job Completion
Phase 1 shall support manual photo attachment to job completion records via the CropMan app.  
- Phase 2 shall investigate WhatsApp Business API integration as a zero-installation worker interface for job dispatch and photo-evidenced completion.  
- Phase 3 may extend to automated visual analysis of submitted photos.  
- The Phase 1 data model shall accommodate photo evidence records without structural change in later phases.

### S08 — Absentee Farm Owner Persona
The Absentee Farm Owner — a remotely located farm owner managing their operation via a cooperative — is a formally recognised future user persona.  
- No specific requirements are captured for this persona in Phase 1.  
- No architectural or design decision shall be made that would prevent this persona being fully supported in Phase 2.  
- Remote visibility, photo evidence workflows, and asynchronous notifications are the critical capabilities this persona requires.  
- *Real-world validation: A developer encountered in transit managed his Indian farm entirely via WhatsApp — workers photographed plots before and after each job. CropMan formalises and extends this proven model.*

---

## Vision Statement

### V01 — CropMan Vision
To provide farmers with an accessible, intelligent agronomy planning and monitoring tool that improves crop quality, reduces waste, and delivers continuity of supply — ultimately improving returns for growers and reducing food costs for consumers.

The system shall be designed to serve a single farming operation initially, with a clear pathway to cooperative, regional, and national scale.

---

## Sign-off

| Role | Name | Date | Status |
|---|---|---|---|
| Project Owner | Terry | 2026-03-24 | Agreed ✓ |

---

*Next review triggered by: any proposed change to scope or vision.*  
*All changes must be committed with a descriptive Git commit message.*  
*Commit message for this version: `docs: scope-and-vision v1.1 — added S07 photo evidence, S08 OFW absentee farmer persona`*
