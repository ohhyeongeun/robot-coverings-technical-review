# Coverings for Metal-Framed Robots: A Technical Review of Living Skin, Replaceable Elastomers, and Self-Healing Electronic Skin

**Author / 저자:** 오현근 (Hyeon-Geun Oh, 吳賢根)  
**Affiliation / 소속:** Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea  
**ORCID:** <https://orcid.org/0009-0007-6327-2520>  
**Version:** Working Paper v0.1.0 (2026-12-24)  
**License:** Dual-licensed — **MIT** (code & Lean 4.37.1 formalization) / **CC-BY-4.0** (paper, docs, figures)

---

## English Overview

This repository hosts the upgraded working paper, verified BibTeX bibliography, and Lean 4.37.1 formal verification for:

> *Coverings for Metal-Framed Robots: A Technical Review of Living Skin, Replaceable Elastomers, and Self-Healing Electronic Skin*

### Repository Structure
- `paper/paper.tex` — Publication-ready LaTeX manuscript (taxonomic review, metal-frame interface analysis, six-criterion weighted MCDA scoring model, Lean 4.37.1 verification summary).
- `paper/references.bib` — 14 verified peer-reviewed references and standards with checked DOIs (no fabricated citations).
- `lean/RobotCoverings.lean` — Pure Lean 4.37.1 formalization (zero Mathlib dependency, zero `sorry`, zero custom `axiom`) verifying internal algebraic invariants of the scoring model.
- `lean/lakefile.toml` & `lean/lean-toolchain` — Pinned to `leanprover/lean4:v4.37.1`.
- `CITATION.cff` — Single SPDX license string (`license: "CC-BY-4.0"`) ready for Zenodo release archiving.
- `LICENSE` — Dual license notice (MIT for code/Lean, CC-BY-4.0 for paper/docs/figures).

### Verified Findings & Key Trade-Offs (Illustrative Rubric)
Using a normalized six-criterion model (`safety`, `durability`, `repair`, `adhesion`, `sensing`, `cost`), all composite scores are exact and machine-checked in Lean 4.37.1:

| Covering Class | Balanced | Industrial | Social HRI | Biohybrid R&D |
| --- | :---: | :---: | :---: | :---: |
| Living Biohybrid Skin | 44.30 | 40.30 | 51.85 | 53.20 |
| Replaceable Elastomer | **81.25** | **84.75** | 79.40 | 76.50 |
| Self-Healing E-Skin | 70.85 | 68.50 | 74.55 | 76.95 |
| Hybrid Modular E-Skin | 80.35 | 80.15 | **82.00** | **82.80** |

*Note: Rubric scores are illustrative engineering estimates for ranking-reversal analysis, not empirical lab measurements.*

### Reproducing Verification & PDF Compilation
```bash
# 1. Verify Lean 4.37.1 proofs
cd lean && lake build

# 2. Compile manuscript PDF (LuaLaTeX recommended for Hangul/Hanja author metadata)
cd ../paper && lualatex paper.tex && bibtex paper && lualatex paper.tex && lualatex paper.tex
```

### Lean 4.37.1 Scope Disclaimer
The Lean 4.37.1 formalization proves **internal logical and algebraic invariants only** (weight normalization, non-negativity, upper boundedness, unanimity, monotonicity, Pareto dominance, homogeneity, additivity, and exact rubric table arithmetic). It does **not** prove external empirical validity, materials-science durability, biocompatibility, ISO safety certification, or real-world robotic performance.

### AI Assistance Disclosure
Large language model assistance was used during literature verification triage, structural manuscript upgrading, LaTeX typesetting, bilingual README authoring, and Lean 4.37.1 proof drafting. All references/DOIs were verified against live web search results, and all Lean proofs were compiled cleanly with `leanprover/lean4:v4.37.1` (0 errors, 0 `sorry`, 0 custom `axiom`).

---

## 한국어 요약 (Korean Summary)

본 저장소는 금속 프레임 기반 로봇(산업용·협동·휴머노이드 로봇)의 외피 기술을 비교·분석한 워킹페이퍼의 업그레이드 공개판(`v0.1.0`)입니다.

### 주요 구성
- `paper/paper.tex` — 비교 분류 체계(생체 하이브리드 생체 피부, 교체형 모듈러 탄성체, 자가치유 전자피부, 하이브리드 모듈러 전자피부), 금속 프레임 결합·부착 인터페이스 분석, 6개 기준 가중 점수 모델, Lean 4.37.1 검증 요약을 담은 LaTeX 원고.
- `paper/references.bib` — 실제 검색으로 DOI를 검증한 동료 심사 논문 및 표준 14편.
- `lean/RobotCoverings.lean` — 외부 Mathlib 의존성 없이 순수 **Lean 4.37.1** 코어로 검증한 내부 대수 불변량 증명 (오류 0, `sorry` 0, 사용자 정의 `axiom` 0).
- `CITATION.cff` — 단일 SPDX 문자열(`license: "CC-BY-4.0"`)을 사용한 인용 메타데이터.
- `LICENSE` — 이중 라이선스 안내 (코드·Lean: **MIT**, 논문·문서·그림: **CC-BY-4.0**).

### Lean 4.37.1 검증 범위 고지 (중요)
본 저장소의 Lean 4.37.1 증명은 점수 모델의 **내부 논리·대수 불변량**(가중치 정규화, 비음성, 상계, 만장일치성, 단조성, 파레토 우위, 동차성, 가법성 및 예시 점수표 연산 정확성)만을 검증합니다. **외부 실증 성능, 재료 내구성, 생체적합성, ISO 안전 인증, 실제 로봇 구동 타당성**을 증명하지 않습니다.

### AI 활용 고지
문헌 검증 보조, 원고 구조 고도화, LaTeX 조판, 한·영 README 작성, Lean 4.37.1 증명 초안 작성에 대규모 언어 모델(AI)의 보조를 받았습니다. 모든 인용 문헌과 DOI는 실제 검색 결과로 확인했으며, Lean 4.37.1 증명은 `lake build`(종료 코드 0)로 직접 기계 검증했습니다.

### Zenodo DOI 발급 안내 (수동 단계)
저장소를 공개(Public) 상태로 유지한 뒤 Zenodo에서 GitHub 연동 스위치를 켜고, GitHub에서 `v0.1.0` 릴리스를 생성하면 아카이브 및 DOI가 자동 발급됩니다. (아직 발급된 DOI는 없으며, 본 문서는 미발급 DOI를 기재하지 않습니다.)

---

**중국어판 / 中文译本:** [PDF](paper/paper.zh.pdf) · [LaTeX](paper/paper.zh.tex) — 내용이 다르면 영어판을 따릅니다. 内容如有出入，以英文版为准。
