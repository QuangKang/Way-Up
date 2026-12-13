# HCMUT Report Style & Template Guide — Way Up! (CO3043)

This guide documents the LaTeX report layout, custom macros, diagram assets, and compilation workflow for the **Mobile Application Development (CO3043)** project report: **Way Up! — Real-Time Multiplayer Vertical Climbing Mobile Game**.

- **Students:**
  - **Tào Nguyễn Quang Khang** (`2352499`) — 50% Workload / 100% Commitment
  - **Phạm Minh Hiếu** (`2352334`) — 50% Workload / 100% Commitment
- **Instructor / Advisor:** **Phan Trần Minh Khuê**

---

## 1. Modular Directory Layout (`docs/report/`)

```text
docs/report/
├── report.tex                             # Entry-point HCMUT report file (compiles to report.pdf)
├── hcmut-report.cls                       # Official HCMUT CSE report class (T5 UTF-8 vntex)
├── codespace.sty                          # Table, code listing & \reportfig{...} helpers
├── .latexmkrc                             # Automated pdflatex + bibtex build configuration
├── .gitignore                             # Ignores auxiliary LaTeX build files
│
├── parts/
│   ├── 00_workload.tex                    # Team Workload Distribution & Contribution (50% / 50%)
│   ├── 01_introduction.tex                # Chapter 1: Introduction, Problem Analysis & Product Overview
│   ├── 02_functional_requirements.tex     # Chapter 2: Functional Requirements & Use Case Analysis
│   ├── 03_non_functional_requirements.tex # Chapter 3: Non-Functional Requirements & Mobile Constraints
│   ├── 04_architecture_design.tex         # Chapter 4: System Architecture & Behavioral Design
│   ├── 05_data_and_api.tex                # Chapter 5: Data Models, Persistence & Communication Contracts
│   ├── 06_ui_ux.tex                       # Chapter 6: UI/UX Design, Screens & Accessibility
│   ├── 07_implementation_testing.tex      # Chapter 7: Implementation, Testing & Deployment Verification
│   └── 08_conclusion.tex                  # Chapter 8: Conclusion & Future Work
│
├── refs/
│   └── ref.bib                            # BibTeX references (IEEEtran style)
│
├── diagrams/                              # 2x High-Resolution Exported UML & Architecture PNGs
│   ├── architecture-deployment.png
│   ├── use-case.png
│   ├── erd.png
│   ├── sequence-room-seed-sync.png
│   ├── sequence-action-validation.png
│   └── state-machine.png
│
└── graphics/
    ├── hcmut.png                          # Official HCMUT BK emblem
    └── screenshots/                       # 8 Verified Mobile App Screenshots (1170x2532)
        ├── 01-lobby.png
        ├── 02-waiting-room.png
        ├── 03-gameplay.png
        ├── 04-results.png
        ├── 05-logbook.png
        ├── 06-offline-setup.png
        ├── 07-settings.png
        └── 08-how-to-play.png
```

---

## 2. Compilation Commands

Run from `docs/report/`:

```bash
latexmk -pdf report.tex
```

Or directly via `pdflatex` and `bibtex`:

```bash
pdflatex -interaction=nonstopmode report.tex
bibtex report
pdflatex -interaction=nonstopmode report.tex
pdflatex -interaction=nonstopmode report.tex
```
