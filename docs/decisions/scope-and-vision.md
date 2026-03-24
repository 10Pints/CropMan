# CropMan — Scope Decisions & Vision Statement

**Project:** CropMan (Crop Management Application)  
**Repository:** CropMan  
**Document:** scope-and-vision.md  
**Version:** 1.0  
**Date:** 2026-03-22  
**Author:** Terry (Project Owner)  
**Status:** Agreed ✓

---

## Purpose

This document records formally agreed scope decisions and the project vision 
statement. These are not requirements — they are the foundational decisions 
that frame and constrain all requirements that follow. Every requirement in 
the Requirements Specification must be consistent with these decisions.

---

## Scope Decisions

### S01 — Application Purpose
This application is a farming operations tool.  
Any pedagogical or academic use at DORSU is explicitly **out of scope** and 
will not influence any requirement, design decision, or architectural choice.

### S02 — Retail Shops Are External Entities
The retail shop(s) associated with the farming operation are treated as 
external entities.  
- No shop management, POS, or retail inventory functionality is in scope.  
- Sales to the shop are transactions like any other customer.  
- The farming business must be free to sell to any buyer.  
- The shop must be free to buy from any supplier.  
- Separation of concerns applies strictly at this business boundary.

### S03 — Multi-Tenant Architecture, Single-Tenant Phase 1
The application shall be **architected for multi-tenant use from day one** — 
capable of supporting multiple farmers and cooperative members.  
- Phase 1 delivery is single-tenant for Terry's farming operation only.  
- Multi-tenant activation is a Phase 2 concern.

### S04 — Extensibility Toward Cooperative and Government Scale
Requirements shall be framed to support future expansion toward a 
cooperative-scale, multi-stakeholder platform — potentially including 
government bodies such as the Department of Agriculture.  
- No requirements for those future stakeholders are captured at this stage.  
- The architecture shall avoid decisions that would make such expansion 
unnecessarily difficult or expensive.  
- This is a **design for the seam** principle — clean interfaces and 
abstractions today, pluggable stakeholders tomorrow.

---

## Vision Statement

### V01 — CropMan Vision
To provide farmers with an accessible, intelligent agronomy planning and 
monitoring tool that improves crop quality, reduces waste, and delivers 
continuity of supply — ultimately improving returns for growers and reducing 
food costs for consumers.

The system shall be designed to serve a single farming operation initially, 
with a clear pathway to cooperative, regional, and national scale.

---

## Sign-off

| Role | Name | Date | Status |
|---|---|---|---|
| Project Owner | Terry | 2026-03-22 | Agreed ✓ |

---

*Next review triggered by: any proposed change to scope or vision.*  
*All changes must be committed with a descriptive Git commit message.*
```

---

Commit message suggestion:
```
docs: add scope decisions and vision statement v1.0