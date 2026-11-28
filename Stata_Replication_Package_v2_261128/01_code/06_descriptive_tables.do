version 18.0
clear
set more off
do "$ROOT/01_code/_config.do"
log using "$LOGS/06_descriptive_tables.log", text replace
use "$PANEL", clear
merge 1:1 firm_id year using "$RESULTS/samples/estimation_sample_flags.dta", assert(match) nogen
merge 1:1 firm_id year using "$RECON", keepusing(usable_experimental) assert(match) nogen
gen double ln_mca = ln(1 + mca_current)
gen byte climate_any = mca_current_original > 0 if !missing(mca_current_original)

* Main table 2 and Appendix C use the pre-singleton extended sample.
preserve
keep if sample_current == 1
assert _N == 28574
tempname desc available
tempfile desc_result available_result
postfile `desc' str24 variable double N mean sd median min max using "`desc_result'"
foreach v in mca_current ln_mca climate_any alcohol_culture $CONTROLS investor_green Pollute {
    quietly summarize `v', detail
    post `desc' ("`v'") (r(N)) (r(mean)) (r(sd)) (r(p50)) (r(min)) (r(max))
}
postclose `desc'
postfile `available' str24 variable double available_N missing_N available_mean missing_mean std_diff using "`available_result'"
foreach v in mca_current alcohol_culture Size Lev ROA Growth CashFlow Pollute {
    quietly summarize `v' if !missing(investor_green)
    local an = r(N)
    local am = r(mean)
    local av = r(Var)
    quietly summarize `v' if missing(investor_green)
    post `available' ("`v'") (`an') (r(N)) (`am') (r(mean)) ((`am'-r(mean))/sqrt((`av'+r(Var))/2))
}
postclose `available'
use "`desc_result'", clear
export delimited using "$RESULTS/descriptive_statistics.csv", replace
use "`available_result'", clear
export delimited using "$RESULTS/green_availability.csv", replace
restore

* Source availability and experimental usability are two distinct POI indicators.
gen byte zero_poi = alcohol_culture_original == 0 if !missing(alcohol_culture_original)
collapse (count) firm_years=firm_id poi_available=alcohol_culture_original mca_available=mca_current_original green_available=investor_green (mean) poi_mean=alcohol_culture_original zero_share=zero_poi source_coverage=poi_source_available (sum) reconstructed_usable=usable_experimental baseline_candidates=sample_current baseline_estimated=esample_table3, by(year)
export delimited using "$RESULTS/annual_sample_counts.csv", replace
log close
