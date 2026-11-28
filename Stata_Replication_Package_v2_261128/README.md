# Stata replication package for Sustainability-4668508 R3

Release R3-20261128-v4 corresponds to manuscript Sustainability-4668508, third-round revision. It reproduces the main regressions, the reported Appendix D comparison, and the cross-version percentile and sample audit. The two derived panels are the inputs for the results reported in manuscript version 3 (20 November) and retained in this revision. The SHA-256 of that submitted clean manuscript PDF is `d0fac72963113df3666957d18a62d0c2ee62a6193c4580765b8f493c29d8459a`. The SHA-256 of the clean manuscript PDF accompanying this release is `b466b31c3963df9e3dd781d916a29a284a78031ba0d0025096ddf23ec2d95b61`. The release adds a cross-version audit and documentation. Use `MANIFEST.csv` to verify file sizes and SHA-256 checksums before replay.

## Software used

- Stata/MP 18.0 for Windows, 64-bit, revision 07 June 2023
- `reghdfe` 6.13.1
- `ftools` 2.50.0

The Stata version and dependency versions are recorded in `05_logs/01_environment_and_data.log` when the package is run.

## Run instructions

1. Extract or copy the complete folder to a writable location.
2. Start Stata 18 and set the working directory to this folder.
3. Run `do 00_master.do`.
4. Check `05_logs` for the six execution logs and `04_results` for coefficients, sample indicators, margins, and figures.

The Stata master and its component scripts resolve paths from this working directory. If the two community packages are absent, install them in Stata with `ssc install ftools` and `ssc install reghdfe`. Both derived panels are included in the ZIP.

## Data files

- `02_data/analysis_panel.dta` is the retained firm-year panel used for the archived AlcoholPOI and MCA regressions. It contains 40,692 distinct firm-year keys, including variables and sample flags for the main models.
- `02_data/reconstructed_poi_panel.dta` contains 40,692 firm-year keys plus derived POI measures, fixed winsorization and eligibility flags. The appendix scripts select the common no-2023 sample from this file.

The analysis panel contains investor_green, the authors' firm-year measure constructed following Zhang et al. (2023) from CSMAR site-visit records. It is 100 times the number of questions about environmental protection divided by the total number of investor questions for the firm-year. Script 03_tables_6_to_7.do standardizes the retained field on the nonmissing observations in the eligible extended sample before fixed-effect singleton removal. Both periods use that reference.

The files are derived analysis panels. Licensed CSMAR inputs, raw annual-report text, and raw commercial provider records are not included. Anyone requesting the source extracts should use the relevant provider's licensed access channel. The archive does not establish that the historical processing artifacts are still obtainable.

## Script map

- `01_environment_and_data.do`: software versions, dependency checks, identifiers, duplicates, missingness, and annual sample coverage.
- `02_tables_3_to_5.do`: baseline models, sequential controls, cluster checks, alternative outcomes, no-2023 models, fixed effects, lag construction, high-zero cells, and `e(sample)` exports.
- `03_tables_6_to_7.do`: InvestorGreen and Pollute interaction models, conditional slopes, confidence intervals, margins, figures, and Johnson-Neyman roots.
- `04_appendix_sensitivity.do`: annual MCA scaling, leave-one-year influence, identical-sample AlcoholPOI/ReconstructedPOI comparisons, radii, categories, and leave-one-category-out checks.
- `05_revision3_audit.do`: fixed-sample percentile comparison, earlier annual z-score result, and matched firm-year candidate and estimation flags for both versions.

- `06_descriptive_tables.do`: summary statistics, annual coverage and retained counts, and InvestorGreen availability comparisons.

`03_documentation/table_script_map.csv` links manuscript items to scripts and outputs.

In Appendix D the revised annual transformations use eligible observations before singleton removal. The common comparison retains the legacy POI availability requirement from the reported model matrix. The legacy measure is used to define sample eligibility only. The audit tracks 22,745 earlier candidates and 22,678 revised candidates, with 360 and 362 fixed-effect singletons removed, respectively. The revised model uses 22,316 observations. On the earlier fixed sample of 22,385 observations, descending minimum ranks give -0.0062 (p = 0.007). Keeping the descending direction and averaging ties gives -0.0057 (p = 0.016). Reversing the direction with average ranks gives +0.0057 (p = 0.016). The revised common sample gives +0.0056 (p = 0.018) under the same increasing-rank rule. The earlier ranks use 22,745 candidates. The revised annual ranks and the first- and 99th-percentile caps for continuous variables use 22,739 eligible records before the 61 missing legacy matches are dropped. Six earlier candidates lacked reconstructed coverage. Tightening eligibility also removed two further singleton observations. The small magnitude change under the increasing-rank rule therefore includes both sample and preprocessing changes. The thresholds are in `03_documentation/audits/winsorization_thresholds.csv`. The changes are recorded in rank_bridge.csv, samples/rank_sample_bridge.csv, and appendix_sensitivity.csv in 04_results.

The rank bridge also replicates the archived coefficient of approximately -0.0002 from the model with standardized AlcoholPOI and MCA in levels. The earlier appendix labelled that row as standardized MCA. The stored standardized MCA outcome gives +0.0185 on the earlier sample, and the revised common-sample MCA z-score yields +0.0181. Check the predictor and outcome columns before comparing these rows. The archived table's standard error for the -0.0002 row does not match the archived regression output and is not used here.

Version 2’s broad-keyword rebuilt POI and version 3’s independently constructed five-category ReconstructedPOI also use different definitions. They are not interchangeable.

See `03_documentation/mca_continuity_audit.md` for the archived panel comparison. Table 6 presents the preferred-sample interaction estimates before the extended models. Both manuscript figures use the extended sample. The Stata script regenerates their marginal estimates and confidence intervals and also plots the preferred-sample InvestorGreen result. For the extended InvestorGreen model the lower Johnson–Neyman boundary is about −0.470 SD. Its upper boundary is outside the observed range. The preferred sample has no real-valued boundary.

## Reproducibility boundary

The Stata scripts reproduce the regressions from retained firm-year variables. The measurement-construction boundary is different:

- Section 3.2.1 documents the original MCA procedure. The complete corpus, original dictionary, training artifacts, unscaled scores, and records identifying the original min-max reference sample are absent. The project panel preserves the analysis-ready values.
- AlcoholPOI is a supplier-provided historical aggregate. The retained materials do not contain every annual snapshot, category crosswalk, coordinate conversion, geocoding diagnostic, or supplier deduplication rule.
- ReconstructedPOI is independently assembled from available POI files under documented rules. It is an exploratory sensitivity measure and is not an exact recreation of AlcoholPOI.

The scripts in `06_measurement_reconstruction_code` document the available POI reconstruction and audit workflow. They are not called by `00_master.do` because they require source files that cannot be redistributed.

## Expected principal results

The Stata run should reproduce the following retained estimates, subject only to display rounding:

- AlcoholPOI extended-period baseline: coefficient -0.0339, p = 0.077, N = 28,208.
- Table 4 common-sample sequence: -0.0579, -0.0577, -0.0574, and -0.0641, with N = 20,476 in every column. This archived comparison excludes 2019 and requires nonfinancial/non-ST status, available POI source data, and complete city, regulation, trust, and commercial-POI controls.
- AlcoholPOI excluding 2023: coefficient -0.0077, p = 0.798, N = 23,707.
- InvestorGreen interaction, full available sample: 0.0361, p = 0.023.
- InvestorGreen interaction excluding 2023: 0.0211, p = 0.307, N = 11,088.
- Pollute difference in slopes, full sample: 0.1750, p < 0.001.
- Pollute difference in slopes, excluding 2023: 0.1787, p < 0.001.

If these values are not reproduced, inspect the corresponding log before using any output.
