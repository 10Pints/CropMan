# CropMan

**A farm operations system built on one idea: smallholder farmers should be able to *prove*, with data, that building soil pays.**

CropMan plans crops, tracks the work, records what was harvested and what it earned, and keeps every result in a structured, auditable form. Over seasons, that data becomes evidence: which practices actually deliver better yields, quality and income, and which do not.

It is designed for farms like those in the Philippines, where labour is hired by the job, owners are often absent, and the cost of getting a decision wrong lands directly on the family.

> **Status: design and database stage.** The requirements, data model and database scripts are written and version-controlled. The mobile app (planned: React Native / Expo) is not yet built. See [Status](#status).

---

## What it is designed to do

- **Plan** crops from reusable "blueprints" (a knowledge base of how a crop is grown), through to a dated crop plan per plot.
- **Run the work** through a job queue and workflow engine. Workers are matched to jobs by recorded competency, and jobs are closed with **photo evidence**.
- **Record outcomes** for every completed crop plan: yield, quality grade, and financial result. This is mandatory in Phase 1, because it is what makes later analysis possible.
- **Manage inputs** with an agrochemical knowledge base: ingredients, brands, and which pests and crops each is registered for.
- **Control access** with role-based permissions and a formal state machine, with every change audit-logged.
- **Support more than one language**, with localised text and language tables in the data model from day one.
- **Scale up cleanly.** It is built multi-tenant from the start (one farm today, cooperatives and regional bodies later), without needing a redesign.

## Why it exists

Regenerative and soil-building practices are widely believed to pay off for small farmers, but good side-by-side evidence is thin. CropMan treats **data integrity as a mission requirement, not a technical preference**: the aim is credible, long-term, comparable records that show what works.

The scope and vision decisions (S01 to S08, V01) are recorded in [`docs/decisions/scope-and-vision.md`](docs/decisions/scope-and-vision.md).

## What is in this repository

| Folder | Contents |
|---|---|
| `docs/requirements/` | Requirements specification: 15 domains, baselined 1 April 2026, currently v1.1 |
| `docs/design/` | Database schema, entity-relationship model, UI wireframes (`cropman-wireframes.html`) |
| `docs/decisions/` | Scope decisions and vision statement |
| `src/SQL/` | SQL Server database: table scripts and a SQL test harness |
| `data/` | Seed and reference data |
| `tests/` | Test notes |

The 15 requirement domains: Master Data, Knowledge Base, Crop Planning, Operational Monitoring, Harvest and Outcomes, Financial Management, Reporting, User Management, Agrochemical Knowledge Base, Weather and Environment, Role-Based Access, State Machine, Job Queue and Workflow, Water Management, and Worker Competency and Training.

## Status

| Area | State |
|---|---|
| Requirements (15 domains) | Baselined, v1.1 |
| Data model and SQL Server schema | Written (34 table scripts so far), with seed data |
| SQL test harness | In place |
| Mobile / web application | **Not yet built** |
| Cross-farm analytics | Out of scope until a later phase |

This repository is deliberately honest about that: the design work is substantial, and the next step is building the application on top of it.

## How it is built

Requirements come first. Every requirement is numbered, testable and traceable to the vision, and nothing is built that cannot be traced back to one. Quality here means *fitness for purpose*. All changes go through Git with descriptive commit messages.

## Where it could go

Phase 2 looks at WhatsApp as a zero-install interface, so a worker can receive a job and send a before-and-after photo from an ordinary phone. Phase 3 considers automated analysis of those photos and cross-farm learning.

## Author

Terry Watts: British farmer and software engineer based in Davao Oriental, Philippines. More than 30 years in software (C++, C#, .NET, SQL Server) alongside regenerative farming.
GitHub: [10Pints](https://github.com/10Pints) · Email: terry.watts.1@gmail.com

## Licence

[Terry: choose a licence, e.g. MIT, or "All rights reserved" for now, and state it here.]
