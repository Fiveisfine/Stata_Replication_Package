# MCA continuity check for R3

The archived version 2 review analysis panel and the retained analysis panel in
this release were joined by firm_id and year with one-to-one validation. All
40,692 keys matched. Both mca_current_original and mca_current had zero value
or missingness mismatches. The first field holds the retained scaled score before
regression winsorization, and the second holds the archived regression value.
The underlying report-level and pre-scaling firm-year values are outside this check.

With authorized access to the earlier analysis file, use
`do 03_documentation/verify_mca_continuity.do "path/to/version-2/review_analysis_panel.dta"`
from this package's root to repeat the comparison. The release contains the
current panel. The earlier panel is needed for this optional cross-version check.

The original analysis also used an independent workbook in historical sample
intersection and sensitivity checks. No workbook score is an outcome in the
revision. Some historical columns remain in the archived inputs solely to
document eligibility and provenance.


The version 2 project panel and the panel used for the version 3 main regressions
also have identical file contents (SHA-256
`fb067d39311f6c387b7d010b3a82a2a4089f9b0a7672a8173b23f0972227a8ab`).
The supplemental workbook covered 2001–2023. Its scaled raw term-frequency
share differs in definition from the project's TF-IDF series. When the
sensitivity analysis shifted to comparing POI definitions on a common sample
while holding the outcome fixed, the separate workbook-outcome rows were
dropped. Its historical availability flag still helps define the intersection.
The retained scaled project series cannot identify which unscaled firm-years
supplied the original min–max endpoints. The Appendix D annual rank and
winsorization reference sets in the README concern later transformations.
