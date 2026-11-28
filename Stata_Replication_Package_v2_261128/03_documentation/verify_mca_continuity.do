version 18.0
clear
set more off
args archived_panel
if `"`archived_panel'"' == "" {
    display as error "Pass the authorized version-2 analysis panel path as the first argument."
    exit 198
}
use `"`archived_panel'"', clear
keep firm_id year mca_current mca_current_original
rename (mca_current mca_current_original) (mca_current_v2 mca_current_original_v2)
isid firm_id year
merge 1:1 firm_id year using "02_data/analysis_panel.dta", assert(match) nogen
assert _N == 40692
assert mca_current == mca_current_v2
assert mca_current_original == mca_current_original_v2
display as result "40,692 firm-year keys matched. No MCA value or missingness differences."
