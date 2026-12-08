# Explainable Emergency Room Triage via Hierarchical Fuzzy Logic

> **21-Input Hierarchical Fuzzy Inference System (11 Subsystems, 15 MATLAB `.fis` Rule Bases, 237 Rules, ZZ-2 Defuzzification)**  
> *Université de Technologie de Compiègne (UTC) — Course SY10: Mathematics of Fuzzy Logic (Fall 2024)*

<p align="center">
  <img src="report/figures/architecture_hierarchy.png" alt="Hierarchical 11-Subsystem Fuzzy Inference Architecture" width="98%"/>
</p>

## Overview

Emergency departments face chronic overcrowding (average wait times exceeding 4 hours) where clinicians must continuously rank incoming patients under high cognitive load. Traditional triage scales rely on coarse discrete categories (e.g., 5-level scales), whereas black-box machine learning models lack the **interpretability and auditability** required in safety-critical healthcare under the **WHO AI Ethics Guidelines** and the **EU AI Act**.

This project designs and implements an **explainable, continuous-logic decision support system** that maps **21 heterogeneous clinical, patient-reported, and hospital-capacity variables** onto a continuous priority score in $[0, 100]$. Every intermediate linguistic state (*subjective severity*, *medical expertise*, *patient discomfort*, *service availability*, *external context*) is explicitly inspectable as a normalized possibility distribution.

> **Medical Disclaimer:** This fuzzy inference system is an academic prototype built for engineering coursework. It has not been audited or validated by medical professionals and is **not** intended for real-world clinical deployment.

---

## System Architecture (11 Hierarchical Subsystems, 237 Rules)

To avoid the combinatorial rule explosion of a monolithic 21-input fuzzy table, the decision tree is decomposed into **11 hierarchical Fuzzy Inference Subsystems (`SIF-1` through `SIF-11`)** implemented across **15 MATLAB `.fis` files** using **Zalila Classification** (for crisp inputs), **Generalized Zalila Inference** ($\min$ conjunction / pseudo-implication, $\max$ aggregation, height normalization with $h_{\min} = 0.25$ for chained fuzzy inputs), and **ZZ-2 parametric defuzzification**:

$$
\text{Score} = \frac{\sum_{k=1}^{6} u_k \cdot \mu_k^2}{\sum_{k=1}^{6} \mu_k^2}, \qquad u = [0,\; 20,\; 40,\; 60,\; 80,\; 100]
$$

| Subsystem | `.fis` File(s) | Inputs | Output Possibility Distribution | Rules |
| :--- | :--- | :--- | :--- | :---: |
| **SIF-1** | `SIFUnOrgane`, `SIFDeuxOrganes`, `SIFTroisOuPlusOrganes` | Affected organs (1 / 2 / 3+), pain level (0–10), pain duration (0–300 min) across Vital / Non-Vital / Body categories | Subjective Severity (`Gn..GTC`, weighted 0.37 / 0.33 / 0.30) | 3 × 15 |
| **SIF-2** | `SIFExperMedOui`, `SIFExperMedNon` | Clinician injury severity (0–10), urgency of action (0–10), relevant medical history (Yes/No) | First Medical Assessment (`eN..eTF`) | 2 × 16 |
| **SIF-3** | `SIFAmpleurOUI`, `SIFAmpleurNON` | Consciousness flag + First Medical Assessment (+ Subjective Severity if conscious) | Injury Magnitude / *Ampleur* (`AN..AE`) | 5 + 30 |
| **SIF-4** | `SIFAgitationTemps` | Patient agitation/anxiety (0–10), waiting time so far (0–300 min) | Patient Discomfort / *Mal-être* (`MN..MF`) | 9 |
| **SIF-5** | `SIFCirconstanceFavorisitante` | Discomfort (`SIF-4`), patient age (0–100: infant, child, adult, senior) | Favoring Circumstances (`FN..FF`) | 16 |
| **SIF-6** | `SIFDisponibiliteService` | Estimated treatment duration (0–240 min), ER occupancy (0–100%) | Service Availability (`PZ..PI`) | 12 |
| **SIF-7** | `SIFPossibiliteIntervention` | Favoring Circumstances (`SIF-5`), Service Availability (`SIF-6`) | Intervention Feasibility (`IP..IF`) | 16 |
| **SIF-8** | `SIFImperatif` | Patient time constraint (0–8 h), clinician-validated constraint importance (0–10) | Time Imperative (`IZ..IMa`) | 12 |
| **SIF-9** | `SIFCircPerso` | Time Imperative (`SIF-8`), patient social/family responsibility factor (0–10) | Personal Circumstances (`CN..CI`) | 16 |
| **SIF-10** | `SIFContexte` | Intervention Feasibility (`SIF-7`), Personal Circumstances (`SIF-9`) | External Context (`CD..CTP`) | 16 |
| **SIF-11** | `SIFPriorite` | Injury Magnitude (`SIF-3`), External Context (`SIF-10`) | **Final Triage Priority (`PN..PE` $\to$ ZZ-2 Score 0–100)** | 28 |

---

## Clinical Case Validation

All 6 clinical scenarios from Chapter 4 of [`report/main.tex`](report/main.tex) were evaluated directly from the 15 `.fis` files (reproduced identically to `0.00` error by our zero-dependency Python verifier):

| Rank | Case | Clinical Scenario | ER Occupancy | Score (/ 100) | Key Insight Demonstrated |
| :---: | :--- | :--- | :---: | :---: | :--- |
| **1** | **Case 5** | 42y driver — severe unrestrained car crash (3 vital organs, pain 10/10, urgency 10/10) | 20% | **92.27** | Immediate life-threatening vital trauma |
| **2** | **Case 2** | 4y child — accidental bleach ingestion (3+ digestive organs, urgency 8/10) | 40% | **80.00** | High medical urgency + pediatric vulnerability |
| **3** | **Case 4** | 28y cyclist — unconscious after crash (severity 6/10, urgency 5/10, 4h care) | 20% | **53.41** | Unconscious branch (`SIFAmpleurOUI`) bypasses pain survey |
| **4** | **Case 1** | 9y child — skateboard arm fracture (pain 6/10, 90 min care) | 40% | **33.85** | Moderate orthopedic trauma under moderate ER load |
| — | *Case 1bis* | *Same patient as Case 1 under lower ER occupancy (sensitivity test)* | *20%* | ***53.41*** | *Demonstrates ER capacity bottleneck sensitivity (+19.6 pts)* |
| **5** | **Case 3** | 34y VIP — minor leg bruise (pain 2/10, urgency 1/10, VIP importance 7/10) | 40% | **20.00** | Proves medical severity strictly outweighs social/time status |

---

## Repository Structure

```text
utc-sy10-fuzzy-emergency-triage/
├── matlab/
│   └── ProjetSY10.m                     # Interactive MATLAB GUI triage runner (requires Fuzzy Logic Toolbox)
├── fis/                                 # All 15 MATLAB Fuzzy Inference System (.fis) definitions (237 rules)
│   ├── SIFUnOrgane.fis ... SIFPriorite.fis
├── python/
│   └── fuzzy_triage_engine.py           # Zero-dependency Python .fis interpreter & clinical benchmark verifier
└── report/
    ├── main.tex                         # Full project report in French (LaTeX, 2000 lines with pgfplots MFs)
    └── figures/
        ├── architecture_hierarchy.png   # Landscape hierarchical flowchart of SIF-1..SIF-11
        ├── Schéma_final.png             # Portrait diagram referenced by main.tex
        ├── docteur.png
        └── UTC_logo.png
```

---

## Quickstart

### Option A — Run Without MATLAB (Pure Python 3, Zero Dependencies)
Verify all 6 clinical triage cases directly from the 15 `.fis` files using only Python's standard library:
```bash
python3 python/fuzzy_triage_engine.py

# Pass --verbose to inspect intermediate fuzzy possibility distributions
python3 python/fuzzy_triage_engine.py --verbose
```

### Option B — Run Interactive Triage GUI in MATLAB
Requires **MATLAB** with the **Fuzzy Logic Toolbox**:
```matlab
cd matlab
ProjetSY10
```
*(Relative paths to `../fis/*.fis` are resolved automatically regardless of your working directory.)*

---

## Academic Context & Authors

This project was developed in **Fall 2024** for the **SY10** (*Mathématiques du Flou : Concepts et Applications*) course at the **Université de Technologie de Compiègne (UTC)**. The complete French report—including Kaufmann notation membership partitions, rule tables, and clinical case studies—is available in [`report/main.tex`](report/main.tex).

* **Authors:** Mathilde Chaberty, **Valentin Lieppe**
* **Supervisors:** Prof. Zyed Zalila, Dimitri Deschamps (UTC)
