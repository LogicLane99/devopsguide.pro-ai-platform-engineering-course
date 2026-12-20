# Corrected course presentations

Course: Build an Internal AI Platform on Kubernetes — devops-guide.pro.

Reference: the consolidated `ai-platform-course` repository, Git commit `35394a3`, dated 2026-12-20. The slides align to that repository's implemented labs and documented limitations, not to an independently live-tested production platform.

## Contents

- `presentations/`: 37 editable PowerPoint files, in the original filenames and course sequence (Videos 1–37).
- `slide-alignment.csv`: per-slide changed visible text and added speaker notes, with before/after values; multiline cells are intentional.
- `DECK_DISCREPANCIES.md`: the existing repository discrepancy ledger for extra context.
- `ALIGNMENT_REPORT.md`: this report and per-deck verification totals.

## Main corrections

- Standardize the ModelEndpoint API, `qwen-chat`, `team-a`, `kind-ai-platform`, and platform namespaces where appropriate to the lesson.
- Replace obsolete or abbreviated demo commands with repository paths and current lesson setup/run/verify commands. Where only a reference is shown, the repository manifest provides the full code.
- Clarify CPU model-serving and nginx stand-in demonstrations; distinguish illustrative output from real student runs.
- Separate the six-resource kro capstone graph and actual GitOps waves from independently installed controllers and optional integrations.
- Distinguish conceptual or extension work (GPU, inference extension, rate limiting, signatures/SBOM, telemetry, OpenCost, agents, MCP, backup/chaos and production hardening) from what is implemented and checked in the lab. Retain the instructional diagrams as design context.
- Add repository-alignment speaker notes without discarding original notes.

## Verification and limits

- All 37 PPTX archives passed CRC checks and opened successfully with two independent presentation readers.
- All 643 slides retained their original order, slide dimensions and per-slide shape count. Existing speaker-note text was preserved.
- 489 visible text edits across 264 slides; 480 slides received repository-alignment speaker notes. All planned edits were found in saved files; no unmatched corrections or rendering errors reported.
- All 643 saved slides were rendered for presentation QA. Original presentation templates, editable shapes and the original slide count were retained; PowerPoint-specific rendering and master/section metadata may differ after export. Visual sampling was performed, not exhaustive manual full-size review in Microsoft PowerPoint.
- No live kind cluster was available. The repository's runtime tests, pinned chart/CRD validation, and optional integrations remain open release gates. Do not treat illustrative output as recorded runtime results. Follow the repository's `versions.md`, `docs/FINAL_REPORT.md`, `docs/DECK_DISCREPANCIES.md`, and lesson READMEs when running labs.

## Per-deck verification

| Video | Slides preserved | Visible edits | Slides with added notes | Export verification |
|---:|---:|---:|---:|---|
| 01 | 11 | 11 | 4 | PASS |
| 02 | 12 | 3 | 8 | PASS |
| 03 | 13 | 3 | 11 | PASS |
| 04 | 13 | 4 | 8 | PASS |
| 05 | 13 | 3 | 10 | PASS |
| 06 | 12 | 2 | 10 | PASS |
| 07 | 13 | 4 | 9 | PASS |
| 08 | 13 | 6 | 10 | PASS |
| 09 | 13 | 4 | 9 | PASS |
| 10 | 13 | 11 | 9 | PASS |
| 11 | 13 | 1 | 5 | PASS |
| 12 | 18 | 4 | 15 | PASS |
| 13 | 18 | 10 | 14 | PASS |
| 14 | 16 | 3 | 9 | PASS |
| 15 | 18 | 33 | 15 | PASS |
| 16 | 16 | 20 | 12 | PASS |
| 17 | 19 | 5 | 13 | PASS |
| 18 | 18 | 8 | 13 | PASS |
| 19 | 19 | 34 | 15 | PASS |
| 20 | 19 | 13 | 15 | PASS |
| 21 | 20 | 13 | 15 | PASS |
| 22 | 18 | 15 | 14 | PASS |
| 23 | 19 | 7 | 11 | PASS |
| 24 | 20 | 34 | 16 | PASS |
| 25 | 19 | 4 | 11 | PASS |
| 26 | 20 | 8 | 15 | PASS |
| 27 | 20 | 11 | 16 | PASS |
| 28 | 20 | 10 | 13 | PASS |
| 29 | 20 | 12 | 14 | PASS |
| 30 | 19 | 7 | 13 | PASS |
| 31 | 20 | 10 | 16 | PASS |
| 32 | 20 | 13 | 17 | PASS |
| 33 | 20 | 6 | 16 | PASS |
| 34 | 20 | 7 | 17 | PASS |
| 35 | 34 | 101 | 32 | PASS |
| 36 | 20 | 36 | 19 | PASS |
| 37 | 14 | 13 | 11 | PASS |

No GitHub publication or repository code modification is part of this slide-only package.
