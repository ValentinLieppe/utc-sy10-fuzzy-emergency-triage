#!/usr/bin/env python3
"""Zero-Dependency Python Interpreter for the MATLAB `.fis` Emergency Triage System.

Parses the exact 15 MATLAB Fuzzy Inference System (`.fis`) rule bases in `fis/` and
executes the full 11-subsystem hierarchical inference pipeline from `matlab/ProjetSY10.m`:
  - Crisp fuzzification via `trimf` and `trapmf` membership functions
  - Zalila Classification & Generalized Zalila inference (`min` AND / pseudo-implication,
    `max` aggregation per output class, height normalization with `hmin = 0.25`)
  - ZZ-2 defuzzification: Score = sum(Conseq * mu^2) / sum(mu^2), Conseq = [0,20,40,60,80,100]

Allows anyone (even without MATLAB / Fuzzy Logic Toolbox) to verify all 6 clinical
triage cases from Chapter 4 of the SY10 report and test custom patient profiles.
"""

from __future__ import annotations

import argparse
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Sequence

FIS_DIR = Path(__file__).resolve().parent.parent / "fis"
HMIN = 0.25
CONSEQ_SCORES = (0.0, 20.0, 40.0, 60.0, 80.0, 100.0)


@dataclass(frozen=True)
class MembershipFunction:
    name: str
    mf_type: str
    params: tuple[float, ...]

    def evaluate(self, x: float) -> float:
        if self.mf_type == "trimf":
            a, b, c = self.params
            if x <= a or x >= c:
                return 1.0 if (a == b == x or b == c == x) else 0.0
            if x == b:
                return 1.0
            if x < b:
                return (x - a) / (b - a) if b > a else 1.0
            return (c - x) / (c - b) if c > b else 1.0

        if self.mf_type == "trapmf":
            a, b, c, d = self.params
            if x < a or x > d:
                return 0.0
            if b <= x <= c:
                return 1.0
            if a <= x < b:
                return (x - a) / (b - a) if b > a else 1.0
            if c < x <= d:
                return (d - x) / (d - c) if d > c else 1.0
            return 0.0

        if self.mf_type == "constant":
            return self.params[0]

        raise ValueError(f"Unsupported membership function type: {self.mf_type}")


@dataclass(frozen=True)
class FuzzySystem:
    name: str
    inputs: tuple[tuple[MembershipFunction, ...], ...]
    output_names: tuple[str, ...]
    rules: tuple[tuple[tuple[int, ...], int], ...]  # (1-based antecedent indices, 1-based consequent index)


@dataclass(frozen=True)
class PatientCase:
    case_id: str
    label: str
    expected_report_score: float
    inconscient: int
    nbr_vitaux: int
    niv_vitaux: float
    dur_vitaux: float
    nbr_non_vitaux: int
    niv_non_vitaux: float
    dur_non_vitaux: float
    nbr_corps: int
    niv_corps: float
    dur_corps: float
    agite: float
    attente: float
    age: float
    temps_charge: float
    occupation: float
    contrainte_temps: float
    importance_contrainte: float
    importance_patient: float
    importance_medecin: float
    urgence: float
    antecedent: int


def parse_fis(path: Path) -> FuzzySystem:
    """Parse a MATLAB `.fis` INI file into inputs, output class names, and rules."""
    section = ""
    name = path.stem
    inputs_map: dict[int, list[MembershipFunction]] = {}
    outputs_map: dict[int, list[str]] = {}
    rules: list[tuple[tuple[int, ...], int]] = []

    mf_re = re.compile(r"^MF\d+='([^']+)':'([^']+)',\[([^\]]+)\]")
    rule_re = re.compile(r"^([\d\s-]+),\s*(\d+)\s*\(")

    for raw_line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if line.startswith("[") and line.endswith("]"):
            section = line[1:-1]
            continue

        if section == "System" and line.startswith("Name="):
            name = line.split("=", 1)[1].strip().strip("'")
        elif section.startswith("Input"):
            idx = int(section.replace("Input", ""))
            m = mf_re.match(line)
            if m:
                params = tuple(float(v) for v in m.group(3).split())
                inputs_map.setdefault(idx, []).append(MembershipFunction(m.group(1), m.group(2), params))
        elif section.startswith("Output"):
            idx = int(section.replace("Output", ""))
            m = mf_re.match(line)
            if m:
                outputs_map.setdefault(idx, []).append(m.group(1))
        elif section == "Rules":
            m = rule_re.match(line)
            if m:
                ants = tuple(int(v) for v in m.group(1).split())
                cons = int(m.group(2))
                rules.append((ants, cons))

    ordered_inputs = tuple(tuple(inputs_map[i]) for i in sorted(inputs_map))
    output_names = tuple(outputs_map.get(1, []))
    return FuzzySystem(name=name, inputs=ordered_inputs, output_names=output_names, rules=tuple(rules))


def eval_zalila_crisp(fis: FuzzySystem, crisp_inputs: Sequence[float]) -> list[float]:
    """Evaluate a FIS with crisp inputs using Zalila Classification (min AND, max aggregation)."""
    csq = [0.0] * len(fis.output_names)
    for ants, cons in fis.rules:
        firing = min(fis.inputs[j][ant_idx - 1].evaluate(crisp_inputs[j]) for j, ant_idx in enumerate(ants))
        if firing > csq[cons - 1]:
            csq[cons - 1] = firing
    return csq


def eval_zalila_fuzzy(
    fis: FuzzySystem,
    fuzzy_or_crisp_inputs: Sequence[Sequence[float] | float],
) -> list[float]:
    """Evaluate a FIS with normalized fuzzy possibility distributions and/or crisp values."""
    csq = [0.0] * len(fis.output_names)
    for ants, cons in fis.rules:
        degrees: list[float] = []
        for j, ant_idx in enumerate(ants):
            inp = fuzzy_or_crisp_inputs[j]
            if isinstance(inp, (int, float)):
                degrees.append(fis.inputs[j][ant_idx - 1].evaluate(float(inp)))
            else:
                degrees.append(float(inp[ant_idx - 1]))
        firing = min(degrees)
        if firing > csq[cons - 1]:
            csq[cons - 1] = firing
    return csq


def normalize_possibility(csq: Sequence[float], hmin: float = HMIN) -> list[float]:
    """Normalize a fuzzy consequence vector if its height reaches at least `hmin`."""
    h = max(csq)
    if h < hmin:
        raise ValueError(f"Height {h:.4f} < hmin ({hmin}): system cannot reach a decision.")
    return [v / h for v in csq]


def evaluate_patient(case: PatientCase, fis_dir: Path = FIS_DIR) -> tuple[float, dict[str, list[float]]]:
    """Run the full 11-subsystem hierarchical fuzzy triage pipeline on a `PatientCase`."""
    cache: dict[str, FuzzySystem] = {}

    def load(fname: str) -> FuzzySystem:
        if fname not in cache:
            cache[fname] = parse_fis(fis_dir / fname)
        return cache[fname]

    def organ_fis(count: int) -> FuzzySystem:
        c = min(count, 3)
        if c == 1:
            return load("SIFUnOrgane.fis")
        if c == 2:
            return load("SIFDeuxOrganes.fis")
        return load("SIFTroisOuPlusOrganes.fis")

    trace: dict[str, list[float]] = {}

    # SIF-1 + Subjective severity aggregation (conscious patients only)
    csq_gravite: list[float] | None = None
    if case.inconscient == 0:
        nv = min(case.nbr_vitaux, 3)
        nnv = min(case.nbr_non_vitaux, 3)
        nc = min(case.nbr_corps, 3)

        csq_v = eval_zalila_crisp(organ_fis(nv), [case.niv_vitaux, min(case.dur_vitaux, 300.0)]) if nv else None
        csq_nv = (
            eval_zalila_crisp(organ_fis(nnv), [case.niv_non_vitaux, min(case.dur_non_vitaux, 300.0)]) if nnv else None
        )
        csq_c = eval_zalila_crisp(organ_fis(nc), [case.niv_corps, min(case.dur_corps, 300.0)]) if nc else None

        if nv == 0 and nnv == 0 and csq_c is not None:
            csq_gravite = csq_c
        elif nv == 0 and nc == 0 and csq_nv is not None:
            csq_gravite = csq_nv
        elif nnv == 0 and nc == 0 and csq_v is not None:
            csq_gravite = csq_v
        elif nv == 0 and csq_c is not None and csq_nv is not None:
            csq_gravite = [0.40 * c + 0.45 * n for c, n in zip(csq_c, csq_nv)]
        elif nnv == 0 and csq_c is not None and csq_v is not None:
            csq_gravite = [0.35 * c + 0.50 * v for c, v in zip(csq_c, csq_v)]
        elif nc == 0 and csq_nv is not None and csq_v is not None:
            csq_gravite = [0.40 * n + 0.55 * v for n, v in zip(csq_nv, csq_v)]
        elif csq_v is not None and csq_nv is not None and csq_c is not None:
            csq_gravite = [0.37 * v + 0.33 * n + 0.30 * c for v, n, c in zip(csq_v, csq_nv, csq_c)]
        else:
            raise ValueError("Conscious patient must have at least one affected organ category.")
        trace["GraviteRessentie"] = csq_gravite

    # SIF-2: First medical assessment
    fis_exp = load("SIFExperMedOui.fis" if case.antecedent == 1 else "SIFExperMedNon.fis")
    csq_exp = eval_zalila_crisp(fis_exp, [case.importance_medecin, case.urgence])
    trace["ExperMed"] = csq_exp

    # SIF-3: Injury severity (Ampleur)
    if case.inconscient == 1:
        csq_ampleur = eval_zalila_fuzzy(load("SIFAmpleurOUI.fis"), [normalize_possibility(csq_exp)])
    else:
        assert csq_gravite is not None
        csq_ampleur = eval_zalila_fuzzy(
            load("SIFAmpleurNON.fis"),
            [normalize_possibility(csq_exp), normalize_possibility(csq_gravite)],
        )
    trace["Ampleur"] = csq_ampleur

    # SIF-4: Discomfort (Mal-être)
    csq_mal_etre = eval_zalila_crisp(load("SIFAgitationTemps.fis"), [case.agite, min(case.attente, 300.0)])
    trace["MalEtre"] = csq_mal_etre

    # SIF-5: Favoring circumstances (Circonstances favorisantes)
    csq_circ_fav = eval_zalila_fuzzy(
        load("SIFCirconstanceFavorisitante.fis"),
        [normalize_possibility(csq_mal_etre), min(case.age, 100.0)],
    )
    trace["CircFav"] = csq_circ_fav

    # SIF-6: Service availability (Disponibilité des services)
    csq_disp = eval_zalila_crisp(
        load("SIFDisponibiliteService.fis"),
        [min(case.temps_charge, 240.0), case.occupation],
    )
    trace["Disponibilite"] = csq_disp

    # SIF-7: Intervention feasibility (Possibilité d'intervention)
    csq_possib = eval_zalila_fuzzy(
        load("SIFPossibiliteIntervention.fis"),
        [normalize_possibility(csq_circ_fav), normalize_possibility(csq_disp)],
    )
    trace["PossibInter"] = csq_possib

    # SIF-8: Patient time imperative (Impératif)
    csq_imp = eval_zalila_crisp(
        load("SIFImperatif.fis"),
        [min(case.contrainte_temps, 8.0), case.importance_contrainte],
    )
    trace["Imperatif"] = csq_imp

    # SIF-9: Personal circumstances (Circonstances personnelles)
    csq_perso = eval_zalila_fuzzy(
        load("SIFCircPerso.fis"),
        [normalize_possibility(csq_imp), case.importance_patient],
    )
    trace["CircPerso"] = csq_perso

    # SIF-10: External context (Contexte)
    csq_contexte = eval_zalila_fuzzy(
        load("SIFContexte.fis"),
        [normalize_possibility(csq_possib), normalize_possibility(csq_perso)],
    )
    trace["Contexte"] = csq_contexte

    # SIF-11: Final Priority Scoring + ZZ-2 defuzzification
    csq_priorite = eval_zalila_fuzzy(
        load("SIFPriorite.fis"),
        [normalize_possibility(csq_ampleur), normalize_possibility(csq_contexte)],
    )
    trace["Priorite"] = csq_priorite

    num = sum(c * (mu**2) for c, mu in zip(CONSEQ_SCORES, csq_priorite))
    den = sum(mu**2 for mu in csq_priorite)
    score = num / den if den > 0 else 0.0
    return score, trace


# Clinical test cases from Chapter 4 of `report/main.tex` & `matlab/ProjetSY10.m`
CLINICAL_CASES: list[PatientCase] = [
    PatientCase(
        "Case 1", "Maël (9y, broken arm, 40% ER load)", 33.85,
        0, 0, 0, 0, 0, 0, 0, 2, 6, 120,
        6, 47, 12, 90, 40, 8, 0, 0, 5, 4, 0,
    ),
    PatientCase(
        "Case 1bis", "Maël (same injury, 20% ER load)", 53.41,
        0, 0, 0, 0, 0, 0, 0, 2, 6, 120,
        6, 47, 12, 90, 20, 8, 0, 0, 5, 4, 0,
    ),
    PatientCase(
        "Case 2", "Gaïa (4y, bleach ingestion, 40% load)", 80.00,
        0, 0, 0, 0, 3, 7, 20, 0, 0, 0,
        6, 5, 4, 45, 40, 8, 0, 0, 8, 8, 0,
    ),
    PatientCase(
        "Case 3", "Angélique (34y, mild bruise, VIP=7)", 20.00,
        0, 0, 0, 0, 0, 0, 0, 1, 2, 45,
        1, 30, 34, 30, 40, 3, 5, 7, 2, 1, 0,
    ),
    PatientCase(
        "Case 4", "Cyclist (28y, unconscious, 20% load)", 53.41,
        1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 10, 28, 240, 20, 0, 0, 0, 6, 5, 0,
    ),
    PatientCase(
        "Case 5", "Nicolas (42y, severe car crash)", 92.27,
        0, 3, 10, 25, 0, 0, 0, 0, 0, 0,
        9, 0, 42, 120, 20, 0, 0, 0, 10, 10, 0,
    ),
]


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Evaluate the 11-subsystem MATLAB .fis Emergency Triage System in pure Python."
    )
    parser.add_argument("--fis-dir", type=Path, default=FIS_DIR, help="Directory containing the 15 .fis files.")
    parser.add_argument("--verbose", action="store_true", help="Print intermediate fuzzy possibility vectors.")
    args = parser.parse_args()

    print("=" * 88)
    print(" UTC SY10 — FUZZY EMERGENCY ROOM TRIAGE SYSTEM (11 SIFs, 15 MATLAB .fis FILES, ZZ-2)")
    print("=" * 88)
    print(f"{'Case':10s} | {'Patient Scenario':38s} | {'Score':8s} | {'Report':8s} | {'Delta':7s}")
    print("-" * 88)

    scored: list[tuple[float, PatientCase]] = []
    for case in CLINICAL_CASES:
        score, trace = evaluate_patient(case, args.fis_dir)
        scored.append((score, case))
        delta = score - case.expected_report_score
        print(
            f"{case.case_id:10s} | {case.label:38s} | {score:8.2f} | "
            f"{case.expected_report_score:8.2f} | {delta:+7.2f}"
        )
        if args.verbose:
            print(f"           Priority vector: {[round(v, 3) for v in trace['Priorite']]}")

    print("\nTriage Order (excluding Case 1bis sensitivity test):")
    primary = [item for item in scored if item[1].case_id != "Case 1bis"]
    for rank, (score, case) in enumerate(sorted(primary, key=lambda x: x[0], reverse=True), start=1):
        print(f"  {rank}. {case.case_id:6s} — {case.label:38s} (Score: {score:5.2f} / 100)")
    print("=" * 88)


if __name__ == "__main__":
    main()
