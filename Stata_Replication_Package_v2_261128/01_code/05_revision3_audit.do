version 18.0
clear
set more off
do "$ROOT/01_code/_config.do"
log using "$LOGS/05_revision3_audit.log", text replace
use "$PANEL", clear
gen byte archived_candidate = sample_common_no2023 == 1
bysort year: egen double archived_n = count(mca_current) if archived_candidate
bysort year: egen double old_rank = rank(mca_current) if archived_candidate, field
bysort year: egen double new_rank = rank(mca_current) if archived_candidate
gen double pct_old = (old_rank - 1)/(archived_n - 1)
gen double pct_new = (new_rank - 1)/(archived_n - 1)
* Descending average ranks reverse the ascending average percentiles exactly.
* With the same direction as pct_old, this isolates the change in tie handling.
gen double pct_desc_avg = 1 - pct_new
tempname H
postfile `H' str40 rule double b se p N using "$RESULTS/rank_bridge.dta", replace
foreach y in pct_old pct_desc_avg pct_new mca_current_z_year {
    reghdfe `y' c.alcohol_culture##i.Pollute $CONTROLS if archived_candidate, absorb(firm_id industry_year) vce(cluster firm_id)
    assert e(N) == 22385
    if "`y'" == "pct_old" {
        gen byte archived_estimation = e(sample)
    }
    else {
        assert archived_estimation == e(sample)
    }
    lincom 1.Pollute#c.alcohol_culture
    post `H' ("`y'") (r(estimate)) (r(se)) (r(p)) (e(N))
}
reghdfe mca_current c.alcohol_z_year##i.Pollute $CONTROLS if archived_candidate, absorb(firm_id industry_year) vce(cluster firm_id)
assert archived_estimation == e(sample)
lincom 1.Pollute#c.alcohol_z_year
post `H' ("archived_exposure_z") (r(estimate)) (r(se)) (r(p)) (e(N))
postclose `H'
preserve
use "$RESULTS/rank_bridge.dta", clear
export delimited using "$RESULTS/rank_bridge.csv", replace
restore
keep firm_id year archived_candidate archived_estimation
tempfile old
save `old'
use "$RECON", clear
merge 1:1 firm_id year using `old', assert(match) nogen
egen byte missing_controls = rowmiss($CONTROLS)
gen byte revised_candidate = v3_main_eligible == 1 & missing_controls == 0 & !missing(current, csmar, old_v2, log_combined_5km, Pollute)
reghdfe current c.csmar##i.Pollute $CONTROLS if revised_candidate, absorb(firm_id industry_year) vce(cluster firm_id)
gen byte revised_estimation = e(sample)
assert e(N) == 22316
gen str38 exclusion = ""
replace exclusion = "ReconstructedPOI coverage" if archived_candidate & !revised_candidate & usable_experimental != 1
replace exclusion = "Missing legacy POI match" if archived_candidate & !revised_candidate & usable_experimental == 1 & missing(old_v2)
assert exclusion != "" if archived_candidate & !revised_candidate
tab exclusion if archived_candidate & !revised_candidate
tab archived_estimation revised_estimation
keep firm_id year archived_candidate revised_candidate archived_estimation revised_estimation exclusion
sort firm_id year
export delimited using "$RESULTS/samples/rank_sample_bridge.csv", replace
log close
