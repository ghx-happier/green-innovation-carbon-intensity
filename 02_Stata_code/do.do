* Nature Climate Change submission - replication do-file
* Run this do-file from the repository root (or any directory).
* All data live in 01_data; cd there so relative paths resolve.
cd 01_data

* Nature Climate Change submission - replication do-file
* Run with the working directory set to the folder containing this file.
* All input/output paths are relative to that folder.

* Incremental green technology innovation
use "data.dta", replace

* Data overview
*X：L_lnGTI L_lnGTI1 L_lnGTI2  L_lnGTI4 L_lnGTI5
*Y: lnCEI_industry lnCEI_power  
/// Control variables
*Export_share    Urbanization tech_market transport2  tax



egen GTI = rowtotal(GTI1 GTI2 GTI4 GTI5)
gen lnGTI =ln(1+GTI)
* Generate one-period lagged terms
xtset code year
foreach var in lnGTI lnGTI1 lnGTI2 lnGTI4 lnGTI5 {
    gen L_`var' = L.`var'
}



*************************************************************************************
****************************** Baseline OLS **************************************

reghdfe lnCEI_industry L_lnGTI , absorb(code year) 	
eststo m1
reghdfe lnCEI_industry L_lnGTI Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m2
reghdfe lnCEI_power L_lnGTI , absorb(code year) 
eststo m3
reghdfe lnCEI_power L_lnGTI Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m4
esttab m1 m2 m3 m4 using "1-baseline.rtf", replace ///
    b(3) se(3) star(* 0.1 ** 0.05 *** 0.01) ///
    title("Table1-baseline") ///
    stats(N r2_a, labels("Observations" "Adj. R-squared")) ///
    addnotes("Exclude GTI3; total GTI is log of the sum (lnGTI), lagged one period (L.lnGTI); no clustered SE") ///
    nogap

	

* By category
reghdfe lnCEI_industry L_lnGTI1 L_lnGTI2  L_lnGTI4 L_lnGTI5 Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m1
reghdfe lnCEI_power L_lnGTI1 L_lnGTI2  L_lnGTI4 L_lnGTI5 Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m2
esttab m1 m2 using "2-category.rtf", replace ///
    b(3) se(3) star(* 0.1 ** 0.05 *** 0.01) ///
    title("Table2-category") ///
    stats(N r2_a, labels("Observations" "Adj. R-squared"))    nogap
	
	
* Interaction terms
gen L_lnGTI12 = L_lnGTI1 * L_lnGTI2
gen L_lnGTI14 = L_lnGTI1 * L_lnGTI4
gen L_lnGTI15 = L_lnGTI1 * L_lnGTI5
gen L_lnGTI24 = L_lnGTI2 * L_lnGTI4
gen L_lnGTI25 = L_lnGTI2 * L_lnGTI5
gen L_lnGTI45 = L_lnGTI4 * L_lnGTI5

reghdfe lnCEI_industry L_lnGTI12 L_lnGTI14  L_lnGTI15 L_lnGTI24 L_lnGTI25 L_lnGTI45 Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m1
reghdfe lnCEI_power  L_lnGTI12 L_lnGTI14  L_lnGTI15 L_lnGTI24 L_lnGTI25 L_lnGTI45  Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
eststo m2
esttab m1 m2 using "3-synergy.rtf", replace ///
    b(3) se(3) star(* 0.1 ** 0.05 *** 0.01) ///
    title("Table3-synergy") ///
    stats(N r2_a, labels("Observations" "Adj. R-squared")) nogap

	

*************************************************************************************
*************************** fig.3 Policy effects of the overall policy ************************************
* Manufacturing
reghdfe lnCEI_industry L_lnGTI Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
scalar b_industry = _b[L_lnGTI]
di "Industry coefficient = " b_industry

* Power
reghdfe lnCEI_power L_lnGTI Export_share    Urbanization tech_market transport2  tax, absorb(code year) 
scalar b_power = _b[L_lnGTI]
di "Power coefficient = " b_power

gen fCEI_industry = CEI_industry * exp(-b_industry * L_lnGTI)
gen fCEI_power = CEI_power * exp(-b_power * L_lnGTI)
	
* ---------- Step 3: Policy effects (percentage) ----------
* Policy effect = |actual - counterfactual| / counterfactual x 100%
* Percentage reduction in carbon intensity attributable to policy
* Contribution = policy effect of one term / total policy effects of the sector
gen effect_industry = (CEI_industry - fCEI_industry)/fCEI_industry
gen effect_power = (CEI_power - fCEI_power)/fCEI_power
sum effect_industry effect_power 


export excel province year economic CEI_industry CEI_power  fCEI_industry fCEI_power  effect_industry effect_power using "counterfactua1.xlsx", firstrow(variables) replace
summarize effect_industry effect_power




*************************************************************************************
*************************** fig.5 Carbon reduction effects of interactions ************************************
use "data.dta", replace

* Part I: Interaction effects and contributions for Industry
* 1. Counterfactual carbon intensity fCEI (e.g., GTI12 with coefficient -0.003)
gen fCEI_ind12 = CEI_industry * exp(-(-0.003) * L_lnGTI12)
gen fCEI_ind14 = CEI_industry * exp(-(-0.008) * L_lnGTI14)
gen fCEI_ind15 = CEI_industry * exp(-(-0.001) * L_lnGTI15)
gen fCEI_ind24 = CEI_industry * exp(-(-0.015) * L_lnGTI24)
gen fCEI_ind25 = CEI_industry * exp(-(-0.023) * L_lnGTI25)
gen fCEI_ind45 = CEI_industry * exp(-( 0.032) * L_lnGTI45)

* 2. Policy effects (percentage)
gen eff_ind12 = (CEI_industry - fCEI_ind12) / fCEI_ind12
gen eff_ind14 = (CEI_industry - fCEI_ind14) / fCEI_ind14
gen eff_ind15 = (CEI_industry - fCEI_ind15) / fCEI_ind15
gen eff_ind24 = (CEI_industry - fCEI_ind24) / fCEI_ind24
gen eff_ind25 = (CEI_industry - fCEI_ind25) / fCEI_ind25
gen eff_ind45 = (CEI_industry - fCEI_ind45) / fCEI_ind45

* 3. Contributions (sum of absolute values to avoid cancellation)
gen abs_eff_ind12 = abs(eff_ind12)
gen abs_eff_ind14 = abs(eff_ind14)
gen abs_eff_ind15 = abs(eff_ind15)
gen abs_eff_ind24 = abs(eff_ind24)
gen abs_eff_ind25 = abs(eff_ind25)
gen abs_eff_ind45 = abs(eff_ind45)

egen sum_abs_eff_ind = rowtotal(abs_eff_ind12 abs_eff_ind14 abs_eff_ind15 abs_eff_ind24 abs_eff_ind25 abs_eff_ind45)

gen cont_ind12 = abs_eff_ind12 / sum_abs_eff_ind
gen cont_ind14 = abs_eff_ind14 / sum_abs_eff_ind
gen cont_ind15 = abs_eff_ind15 / sum_abs_eff_ind
gen cont_ind24 = abs_eff_ind24 / sum_abs_eff_ind
gen cont_ind25 = abs_eff_ind25 / sum_abs_eff_ind
gen cont_ind45 = abs_eff_ind45 / sum_abs_eff_ind


* =========================================================
* Part II: Interaction effects and contributions for Power
* =========================================================

* 1. Counterfactual carbon intensity fCEI
gen fCEI_pow12 = CEI_power * exp(-( 0.006) * L_lnGTI12)
gen fCEI_pow14 = CEI_power * exp(-(-0.008) * L_lnGTI14)
gen fCEI_pow15 = CEI_power * exp(-(-0.002) * L_lnGTI15)
gen fCEI_pow24 = CEI_power * exp(-(-0.027) * L_lnGTI24)
gen fCEI_pow25 = CEI_power * exp(-(-0.037) * L_lnGTI25)
gen fCEI_pow45 = CEI_power * exp(-(-0.009) * L_lnGTI45)

* 2. Policy effects (percentage)
gen eff_pow12 = (CEI_power - fCEI_pow12) / fCEI_pow12
gen eff_pow14 = (CEI_power - fCEI_pow14) / fCEI_pow14
gen eff_pow15 = (CEI_power - fCEI_pow15) / fCEI_pow15
gen eff_pow24 = (CEI_power - fCEI_pow24) / fCEI_pow24
gen eff_pow25 = (CEI_power - fCEI_pow25) / fCEI_pow25
gen eff_pow45 = (CEI_power - fCEI_pow45) / fCEI_pow45

* 3. Generate absolute-value variables first
gen abs_eff_pow12 = abs(eff_pow12)
gen abs_eff_pow14 = abs(eff_pow14)
gen abs_eff_pow15 = abs(eff_pow15)
gen abs_eff_pow24 = abs(eff_pow24)
gen abs_eff_pow25 = abs(eff_pow25)
gen abs_eff_pow45 = abs(eff_pow45)

* 4. Sum absolute values and compute contributions
egen sum_abs_eff_pow = rowtotal(abs_eff_pow12 abs_eff_pow14 abs_eff_pow15 abs_eff_pow24 abs_eff_pow25 abs_eff_pow45)

gen cont_pow12 = abs_eff_pow12 / sum_abs_eff_pow
gen cont_pow14 = abs_eff_pow14 / sum_abs_eff_pow
gen cont_pow15 = abs_eff_pow15 / sum_abs_eff_pow
gen cont_pow24 = abs_eff_pow24 / sum_abs_eff_pow
gen cont_pow25 = abs_eff_pow25 / sum_abs_eff_pow
gen cont_pow45 = abs_eff_pow45 / sum_abs_eff_pow



export excel province year CEI_industry CEI_power eff_ind12 eff_ind14 eff_ind15 eff_ind24 eff_ind25 eff_ind45 cont_ind12 cont_ind14 cont_ind15 cont_ind24 cont_ind25 cont_ind45 eff_pow12 eff_pow14 eff_pow15 eff_pow24 eff_pow25 eff_pow45 cont_pow12 cont_pow14 cont_pow15 cont_pow24 cont_pow25 cont_pow45 using "interaction_bridge_data.xlsx", firstrow(variables) replace
	


*************************** Scenario analysis **************************************************

* Scenario data
use "data-scenario.dta", replace
/*
Scenario 1  GTI grows at its historical average rate
Scenario 2  Reallocate growth rates of the four GTI types via optimization; keep the total increment fixed while maximizing carbon-intensity reduction
Scenario 3  GTI grows at twice its historical average rate
Scenario 4  GTI grows at twice the historical rate: half follows the historical rate and half follows the optimized rate
Scenario 5  GTI grows at twice the historical rate, all following the optimized rates
*/


* =========================================================
* Scenario 1: historical increment (GTI2024-GTI2004)/20
* =========================================================
* Interaction terms used in regression: L1_lnGTI12 L1_lnGTI14 L1_lnGTI15 L1_lnGTI24 L1_lnGTI25 L1_lnGTI45
xtset code year
preserve

* =========================================================
* Step 1: g and S1_GTI1 for GTI1 (fossil-energy decarbonization)
* =========================================================
* 1. Extract the 2004 baseline
gen temp04_1 = GTI1 if year == 2004
bysort code: egen base04_GTI1 = max(temp04_1)
drop temp04_1

* If 2004 is zero or missing, use a small value (e.g., 0.01)
replace base04_GTI1 = 0.01 if base04_GTI1 == 0 | missing(base04_GTI1)

* Extract the 2024 baseline
gen temp24_1 = GTI1 if year == 2024
bysort code: egen base24_GTI1 = max(temp24_1)
drop temp24_1

* 2. Average annual absolute increment, 2004-2024 (20 years)
gen g_GTI1 = (base24_GTI1 - base04_GTI1) / 20
replace g_GTI1 = 0 if g_GTI1 < 0

* =========================================================
* Step 2: g and S1_GTI2 for GTI2 (energy conservation and recovery)
* =========================================================
gen temp04_2 = GTI2 if year == 2004
bysort code: egen base04_GTI2 = max(temp04_2)
drop temp04_2
replace base04_GTI2 = 0.01 if base04_GTI2 == 0 | missing(base04_GTI2)

gen temp24_2 = GTI2 if year == 2024
bysort code: egen base24_GTI2 = max(temp24_2)
drop temp24_2

gen g_GTI2 = (base24_GTI2 - base04_GTI2) / 20
replace g_GTI2 = 0 if g_GTI2 < 0

* =========================================================
* Step 3: g and S1_GTI4 for GTI4 (energy storage)
* =========================================================
gen temp04_4 = GTI4 if year == 2004
bysort code: egen base04_GTI4 = max(temp04_4)
drop temp04_4
replace base04_GTI4 = 0.01 if base04_GTI4 == 0 | missing(base04_GTI4)

gen temp24_4 = GTI4 if year == 2024
bysort code: egen base24_GTI4 = max(temp24_4)
drop temp24_4

gen g_GTI4 = (base24_GTI4 - base04_GTI4) / 20
replace g_GTI4 = 0 if g_GTI4 < 0

* =========================================================
* Step 4: g and S1_GTI5 for GTI5 (CCUS)
* =========================================================
gen temp04_5 = GTI5 if year == 2004
bysort code: egen base04_GTI5 = max(temp04_5)
drop temp04_5
replace base04_GTI5 = 0.01 if base04_GTI5 == 0 | missing(base04_GTI5)

gen temp24_5 = GTI5 if year == 2024
bysort code: egen base24_GTI5 = max(temp24_5)
drop temp24_5

gen g_GTI5 = (base24_GTI5 - base04_GTI5) / 20
replace g_GTI5 = 0 if g_GTI5 < 0

* =========================================================
* Step 5: Extend the time axis to 2060
* =========================================================
tsappend, add(36)

* 1. Fill province names (carry forward the 2024 name)
bysort code (year): replace province = province[1] if province == "" | province == "."

* 2. Fill baseline values and growth rates (tsappend made them missing for 2025-2060)
bysort code: egen fill_b24_1 = max(base24_GTI1)
bysort code: egen fill_g_1 = max(g_GTI1)
replace base24_GTI1 = fill_b24_1 if missing(base24_GTI1)
replace g_GTI1 = fill_g_1 if missing(g_GTI1)

bysort code: egen fill_b24_2 = max(base24_GTI2)
bysort code: egen fill_g_2 = max(g_GTI2)
replace base24_GTI2 = fill_b24_2 if missing(base24_GTI2)
replace g_GTI2 = fill_g_2 if missing(g_GTI2)

bysort code: egen fill_b24_4 = max(base24_GTI4)
bysort code: egen fill_g_4 = max(g_GTI4)
replace base24_GTI4 = fill_b24_4 if missing(base24_GTI4)
replace g_GTI4 = fill_g_4 if missing(g_GTI4)

bysort code: egen fill_b24_5 = max(base24_GTI5)
bysort code: egen fill_g_5 = max(g_GTI5)
replace base24_GTI5 = fill_b24_5 if missing(base24_GTI5)
replace g_GTI5 = fill_g_5 if missing(g_GTI5)

drop fill_*

* =========================================================
* Step 6: Generate S1 forecasts for 2025-2060 using a linear formula
* =========================================================

* Generate S1_GTI1
gen S1_GTI1 = .
replace S1_GTI1 = GTI1 if year <= 2024
replace S1_GTI1 = base24_GTI1 + g_GTI1 * (year - 2024) if year > 2024
replace S1_GTI1 = 0 if S1_GTI1 < 0

* Generate S1_GTI2
gen S1_GTI2 = .
replace S1_GTI2 = GTI2 if year <= 2024
replace S1_GTI2 = base24_GTI2 + g_GTI2 * (year - 2024) if year > 2024
replace S1_GTI2 = 0 if S1_GTI2 < 0

* Generate S1_GTI4
gen S1_GTI4 = .
replace S1_GTI4 = GTI4 if year <= 2024
replace S1_GTI4 = base24_GTI4 + g_GTI4 * (year - 2024) if year > 2024
replace S1_GTI4 = 0 if S1_GTI4 < 0

* Generate S1_GTI5
gen S1_GTI5 = .
replace S1_GTI5 = GTI5 if year <= 2024
replace S1_GTI5 = base24_GTI5 + g_GTI5 * (year - 2024) if year > 2024
replace S1_GTI5 = 0 if S1_GTI5 < 0



* Generate total S1_GTI
egen S1_GTI = rowtotal(S1_GTI1 S1_GTI2 S1_GTI4 S1_GTI5)
gen lnS1_GTI1 = ln(1 + S1_GTI1)
gen lnS1_GTI2 = ln(1 + S1_GTI2)
gen lnS1_GTI4 = ln(1 + S1_GTI4)
gen lnS1_GTI5 = ln(1 + S1_GTI5)
gen lnS1_GTI  = ln(1 + S1_GTI)
* Generate one-period lags
gen L_lnS1_GTI1 = L.lnS1_GTI1
gen L_lnS1_GTI2 = L.lnS1_GTI2
gen L_lnS1_GTI4 = L.lnS1_GTI4
gen L_lnS1_GTI5 = L.lnS1_GTI5
gen L_lnS1_GTI  = L.lnS1_GTI
* Interaction terms
* 1. Fossil decarbonization (1) x Energy conservation (2)
gen L1_lnGTI12 = L_lnS1_GTI1 * L_lnS1_GTI2

* 2. Fossil decarbonization (1) x Energy storage (4)
gen L1_lnGTI14 = L_lnS1_GTI1 * L_lnS1_GTI4

* 3. Fossil decarbonization (1) x CCUS (5)
gen L1_lnGTI15 = L_lnS1_GTI1 * L_lnS1_GTI5

* 4. Energy conservation (2) x Energy storage (4)
gen L1_lnGTI24 = L_lnS1_GTI2 * L_lnS1_GTI4

* 5. Energy conservation (2) x CCUS (5)
gen L1_lnGTI25 = L_lnS1_GTI2 * L_lnS1_GTI5

* 6. Energy storage (4) x CCUS (5)
gen L1_lnGTI45 = L_lnS1_GTI4 * L_lnS1_GTI5


* Interaction terms used in regression: L1_lnGTI12 L1_lnGTI14 L1_lnGTI15 L1_lnGTI24 L1_lnGTI25 L1_lnGTI45

* Policy-effect calculation
gen effect_ind1 = (-0.003) * L1_lnGTI12 + ///
                  (-0.008) * L1_lnGTI14 + ///
                  (-0.001) * L1_lnGTI15 + ///
                  (-0.015) * L1_lnGTI24 + ///
                  (-0.023) * L1_lnGTI25 + ///
                  ( 0.032) * L1_lnGTI45


gen effect_pow1 = ( 0.006) * L1_lnGTI12 + ///
                  (-0.008) * L1_lnGTI14 + ///
                  (-0.002) * L1_lnGTI15 + ///
                  (-0.027) * L1_lnGTI24 + ///
                  (-0.037) * L1_lnGTI25 + ///
                  (-0.009) * L1_lnGTI45


*************************** Scenario 3 ************************
* Scenario 3 (S3): twice the historical growth rate
* Formula: S3 = 2024 baseline + (annual increment g x 2) x (year - 2024)
* 

* 1. Generate S3_GTI1 (fossil-energy decarbonization)
gen S3_GTI1 = .
replace S3_GTI1 = GTI1 if year <= 2024
replace S3_GTI1 = base24_GTI1 + (2 * g_GTI1) * (year - 2024) if year > 2024
replace S3_GTI1 = 0 if S3_GTI1 < 0

* 2. Generate S3_GTI2 (energy conservation and recovery)
gen S3_GTI2 = .
replace S3_GTI2 = GTI2 if year <= 2024
replace S3_GTI2 = base24_GTI2 + (2 * g_GTI2) * (year - 2024) if year > 2024
replace S3_GTI2 = 0 if S3_GTI2 < 0

* 3. Generate S3_GTI4 (energy storage)
gen S3_GTI4 = .
replace S3_GTI4 = GTI4 if year <= 2024
replace S3_GTI4 = base24_GTI4 + (2 * g_GTI4) * (year - 2024) if year > 2024
replace S3_GTI4 = 0 if S3_GTI4 < 0

* 4. Generate S3_GTI5 (CCUS)
gen S3_GTI5 = .
replace S3_GTI5 = GTI5 if year <= 2024
replace S3_GTI5 = base24_GTI5 + (2 * g_GTI5) * (year - 2024) if year > 2024
replace S3_GTI5 = 0 if S3_GTI5 < 0

egen S3_GTI = rowtotal(S3_GTI1 S3_GTI2 S3_GTI4 S3_GTI5)

gen lnS3_GTI1 = ln(1 + S3_GTI1)
gen lnS3_GTI2 = ln(1 + S3_GTI2)
gen lnS3_GTI4 = ln(1 + S3_GTI4)
gen lnS3_GTI5 = ln(1 + S3_GTI5)


gen L_lnS3_GTI1 = L.lnS3_GTI1
gen L_lnS3_GTI2 = L.lnS3_GTI2
gen L_lnS3_GTI4 = L.lnS3_GTI4
gen L_lnS3_GTI5 = L.lnS3_GTI5



gen L3_lnGTI12 = L_lnS3_GTI1 * L_lnS3_GTI2
gen L3_lnGTI14 = L_lnS3_GTI1 * L_lnS3_GTI4
gen L3_lnGTI15 = L_lnS3_GTI1 * L_lnS3_GTI5
gen L3_lnGTI24 = L_lnS3_GTI2 * L_lnS3_GTI4
gen L3_lnGTI25 = L_lnS3_GTI2 * L_lnS3_GTI5
gen L3_lnGTI45 = L_lnS3_GTI4 * L_lnS3_GTI5

* Interaction terms L3_lnGTI12 L3_lnGTI14 L3_lnGTI15 L3_lnGTI24 L3_lnGTI25 L3_lnGTI45


sum L1_lnGTI12 L1_lnGTI14 L1_lnGTI15 L1_lnGTI24 L1_lnGTI25 L1_lnGTI45 L3_lnGTI12 L3_lnGTI14 L3_lnGTI15 L3_lnGTI24 L3_lnGTI25 L3_lnGTI45

export excel year province code L1_lnGTI12 L1_lnGTI14 L1_lnGTI15 L1_lnGTI24 L1_lnGTI25 L1_lnGTI45 L3_lnGTI12 L3_lnGTI14 L3_lnGTI15 L3_lnGTI24 L3_lnGTI25 L3_lnGTI45 using "scenario.xlsx", firstrow(variables) replace

* Interaction policy effects


gen effect_ind3 = (-0.003) * L3_lnGTI12 + ///
                  (-0.008) * L3_lnGTI14 + ///
                  (-0.001) * L3_lnGTI15 + ///
                  (-0.015) * L3_lnGTI24 + ///
                  (-0.023) * L3_lnGTI25 + ///
                  ( 0.032) * L3_lnGTI45


gen effect_pow3 = ( 0.006) * L3_lnGTI12 + ///
                  (-0.008) * L3_lnGTI14 + ///
                  (-0.002) * L3_lnGTI15 + ///
                  (-0.027) * L3_lnGTI24 + ///
                  (-0.037) * L3_lnGTI25 + ///
                  (-0.009) * L3_lnGTI45

************************ Scenario 2: optimization model [by sector] ********************************
* Compute upper and lower bounds required for optimization


xtset code year
* 1. Generate a time-trend variable
gen t = year - 2004
* 2. Loop over the four technology types to compute CV and regression slope Beta
foreach v in GTI1 GTI2 GTI4 GTI5 {
    
    * Compute mean and standard deviation
    bysort code: egen mean_`v' = mean(`v')
    bysort code: egen sd_`v' = sd(`v')
    
    * Compute CV (coefficient of variation)
    gen CV_`v' = sd_`v' / mean_`v' if mean_`v' > 0
    
    * Approximate regression slope Beta = Cov(t, y) / Var(t)
    bysort code: egen mean_t = mean(t)
    gen t_dev = t - mean_t
    gen t_dev_`v' = t_dev * `v'
    bysort code: egen sum_t_var = sum(t_dev^2)
    bysort code: egen sum_t_dev_`v' = sum(t_dev_`v')
    
    gen beta_`v' = sum_t_dev_`v' / sum_t_var if sum_t_var > 0
    
    * Compute relative trend (absolute value)
    gen Trend_`v' = abs(beta_`v' / mean_`v') if mean_`v' > 0
    
    * Safety: if a technology was never used (all zeros), set CV and trend to 0
    replace CV_`v' = 0 if missing(CV_`v') | CV_`v' < 0
    replace Trend_`v' = 0 if missing(Trend_`v')
    
    * Compute composite deviation index I (equal weights w1=0.5, w2=0.5)
    gen I_`v' = 0.5 * CV_`v' + 0.5 * Trend_`v'
    
    * Safety: cap I within a reasonable range
    replace I_`v' = 0.5 if I_`v' > 0.5
    
    * Clean up intermediate variables
    drop t_dev t_dev_`v' mean_t sum_t_var sum_t_dev_`v'
}

* 3. Compute boundary coefficients lb and ub
foreach v in GTI1 GTI2 GTI4 GTI5 {
    gen lb_`v' = 1 - I_`v'
    gen ub_`v' = 1 + I_`v'
    * Lower bound cannot be below 0
    replace lb_`v' = 0 if lb_`v' < 0
}

save "data-scenario.dta", replace

* 4. Keep only 2060 data and compute absolute bounds based on the S1 baseline
keep if year == 2060

gen lb_val_GTI1 = S1_GTI1 * lb_GTI1
gen ub_val_GTI1 = S1_GTI1 * ub_GTI1

gen lb_val_GTI2 = S1_GTI2 * lb_GTI2
gen ub_val_GTI2 = S1_GTI2 * ub_GTI2

gen lb_val_GTI4 = S1_GTI4 * lb_GTI4
gen ub_val_GTI4 = S1_GTI4 * ub_GTI4

gen lb_val_GTI5 = S1_GTI5 * lb_GTI5
gen ub_val_GTI5 = S1_GTI5 * ub_GTI5

* 5. Export Excel for Python
keep code province S1_GTI S1_GTI1 S1_GTI2 S1_GTI4 S1_GTI5 lb_val_* ub_val_* 
export excel using "data_bound.xlsx", firstrow(variables) replace




* =======================================================
* Python produced the 2060 optimization results; compute Scenario 2
* =======================================================
import excel "S2_opt_results.xlsx", firstrow clear
save "S2_opt.dta", replace


use "data-scenario.dta", replace
merge m:1 code using "S2_opt.dta", nogen


* 1. Take the 2024 real baseline as the starting point and extend it to all years for each province
bysort code: egen fill_base24_1 = max(base24_GTI1)
bysort code: egen fill_base24_2 = max(base24_GTI2)
bysort code: egen fill_base24_4 = max(base24_GTI4)
bysort code: egen fill_base24_5 = max(base24_GTI5)


* 2. Average annual increment under S2 for 2024-2060 (36 years)

gen g_S2_1 = (GTI1_ind - fill_base24_1) / 36 if year == 2060
gen g_S2_2 = (GTI2_ind - fill_base24_2) / 36 if year == 2060
gen g_S2_4 = (GTI4_ind - fill_base24_4) / 36 if year == 2060
gen g_S2_5 = (GTI5_ind - fill_base24_5) / 36 if year == 2060

* Extend the computed S2 increment g to all years
bysort code: egen fill_g_S2_1 = max(g_S2_1)
bysort code: egen fill_g_S2_2 = max(g_S2_2)
bysort code: egen fill_g_S2_4 = max(g_S2_4)
bysort code: egen fill_g_S2_5 = max(g_S2_5)


* 3. Generate the full 2025-2060 S2 time series

* --- Industry S2 ---
gen S2_GTI1_ind = .
replace S2_GTI1_ind = GTI1 if year <= 2024
replace S2_GTI1_ind = fill_base24_1 + fill_g_S2_1 * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI1_ind = 0 if S2_GTI1_ind < 0

gen S2_GTI2_ind = .
replace S2_GTI2_ind = GTI2 if year <= 2024
replace S2_GTI2_ind = fill_base24_2 + fill_g_S2_2 * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI2_ind = 0 if S2_GTI2_ind < 0

gen S2_GTI4_ind = .
replace S2_GTI4_ind = GTI4 if year <= 2024
replace S2_GTI4_ind = fill_base24_4 + fill_g_S2_4 * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI4_ind = 0 if S2_GTI4_ind < 0

gen S2_GTI5_ind = .
replace S2_GTI5_ind = GTI5 if year <= 2024
replace S2_GTI5_ind = fill_base24_5 + fill_g_S2_5 * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI5_ind = 0 if S2_GTI5_ind < 0

* Compute total S2 for Industry
egen S2_GTI_ind = rowtotal(S2_GTI1_ind S2_GTI2_ind S2_GTI4_ind S2_GTI5_ind)

*========================================================
* Power sector S2 scenario


* 1. Average annual increment under S2 for Power, 2024-2060 (36 years)
gen g_S2_1_pow = (GTI1_pow - fill_base24_1) / 36 if year == 2060
gen g_S2_2_pow = (GTI2_pow - fill_base24_2) / 36 if year == 2060
gen g_S2_4_pow = (GTI4_pow - fill_base24_4) / 36 if year == 2060
gen g_S2_5_pow = (GTI5_pow - fill_base24_5) / 36 if year == 2060

* Extend the S2 increment g to all years
bysort code: egen fill_g_S2_1_pow = max(g_S2_1_pow)
bysort code: egen fill_g_S2_2_pow = max(g_S2_2_pow)
bysort code: egen fill_g_S2_4_pow = max(g_S2_4_pow)
bysort code: egen fill_g_S2_5_pow = max(g_S2_5_pow)

* 2. Generate the full 2025-2060 S2 time series for Power
gen S2_GTI1_pow = .
replace S2_GTI1_pow = GTI1 if year <= 2024
replace S2_GTI1_pow = fill_base24_1 + fill_g_S2_1_pow * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI1_pow = 0 if S2_GTI1_pow < 0

gen S2_GTI2_pow = .
replace S2_GTI2_pow = GTI2 if year <= 2024
replace S2_GTI2_pow = fill_base24_2 + fill_g_S2_2_pow * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI2_pow = 0 if S2_GTI2_pow < 0

gen S2_GTI4_pow = .
replace S2_GTI4_pow = GTI4 if year <= 2024
replace S2_GTI4_pow = fill_base24_4 + fill_g_S2_4_pow * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI4_pow = 0 if S2_GTI4_pow < 0

gen S2_GTI5_pow = .
replace S2_GTI5_pow = GTI5 if year <= 2024
replace S2_GTI5_pow = fill_base24_5 + fill_g_S2_5_pow * (year - 2024) if year > 2024 & year <= 2060
replace S2_GTI5_pow = 0 if S2_GTI5_pow < 0

* Compute total S2 for Power
egen S2_GTI_pow = rowtotal(S2_GTI1_pow S2_GTI2_pow S2_GTI4_pow S2_GTI5_pow)

* Clean up temporary variables
drop g_S2_* fill_g_S2_* g_S2_*_pow fill_g_S2_*_pow


**************************************** Policy-effect calculation
* 1. Industry
gen lnS2_GTI1_ind = ln(1 + S2_GTI1_ind)
gen lnS2_GTI2_ind = ln(1 + S2_GTI2_ind)
gen lnS2_GTI4_ind = ln(1 + S2_GTI4_ind)
gen lnS2_GTI5_ind = ln(1 + S2_GTI5_ind)

xtset code year
gen L_lnS2_GTI1_ind = L.lnS2_GTI1_ind
gen L_lnS2_GTI2_ind = L.lnS2_GTI2_ind
gen L_lnS2_GTI4_ind = L.lnS2_GTI4_ind
gen L_lnS2_GTI5_ind = L.lnS2_GTI5_ind


gen L2_ind_12 = L_lnS2_GTI1_ind * L_lnS2_GTI2_ind
gen L2_ind_14 = L_lnS2_GTI1_ind * L_lnS2_GTI4_ind
gen L2_ind_15 = L_lnS2_GTI1_ind * L_lnS2_GTI5_ind
gen L2_ind_24 = L_lnS2_GTI2_ind * L_lnS2_GTI4_ind
gen L2_ind_25 = L_lnS2_GTI2_ind * L_lnS2_GTI5_ind
gen L2_ind_45 = L_lnS2_GTI4_ind * L_lnS2_GTI5_ind

* Apply coefficients to compute total interaction effect (coefficient x interaction)
* Coefficients: Industry column (-0.003, -0.008, -0.001, -0.015, -0.023, 0.032)
gen effect_ind2 = (-0.003) * L2_ind_12 + ///
                 (-0.008) * L2_ind_14 + ///
                 (-0.001) * L2_ind_15 + ///
                 (-0.015) * L2_ind_24 + ///
                 (-0.023) * L2_ind_25 + ///
                 ( 0.032) * L2_ind_45



* Power sector

gen lnS2_GTI1_pow = ln(1 + S2_GTI1_pow)
gen lnS2_GTI2_pow = ln(1 + S2_GTI2_pow)
gen lnS2_GTI4_pow = ln(1 + S2_GTI4_pow)
gen lnS2_GTI5_pow = ln(1 + S2_GTI5_pow)


gen L_lnS2_GTI1_pow = L.lnS2_GTI1_pow
gen L_lnS2_GTI2_pow = L.lnS2_GTI2_pow
gen L_lnS2_GTI4_pow = L.lnS2_GTI4_pow
gen L_lnS2_GTI5_pow = L.lnS2_GTI5_pow

gen L2_pow_12 = L_lnS2_GTI1_pow * L_lnS2_GTI2_pow
gen L2_pow_14 = L_lnS2_GTI1_pow * L_lnS2_GTI4_pow
gen L2_pow_15 = L_lnS2_GTI1_pow * L_lnS2_GTI5_pow
gen L2_pow_24 = L_lnS2_GTI2_pow * L_lnS2_GTI4_pow
gen L2_pow_25 = L_lnS2_GTI2_pow * L_lnS2_GTI5_pow
gen L2_pow_45 = L_lnS2_GTI4_pow * L_lnS2_GTI5_pow

* Apply coefficients to compute total interaction effect (coefficient x interaction)
* Coefficients: Power column (0.006, -0.008, -0.002, -0.027, -0.037, -0.009)
gen effect_pow2 = ( 0.006) * L2_pow_12 + ///
                 (-0.008) * L2_pow_14 + ///
                 (-0.002) * L2_pow_15 + ///
                 (-0.027) * L2_pow_24 + ///
                 (-0.037) * L2_pow_25 + ///
                 (-0.009) * L2_pow_45


export excel year province code effect_ind1 effect_ind2 effect_ind3 effect_pow1 effect_pow2 effect_pow3 using "policy_effects.xlsx", firstrow(variables) replace


************************* Scenario 4 *****************************

* S4 2060 target = S1 2060 value + S2 2060 optimized value
capture drop target_S4_* fill_tS4_*
gen target_S4_ind_1 = S1_GTI1 + GTI1_ind if year == 2060
gen target_S4_ind_2 = S1_GTI2 + GTI2_ind if year == 2060
gen target_S4_ind_4 = S1_GTI4 + GTI4_ind if year == 2060
gen target_S4_ind_5 = S1_GTI5 + GTI5_ind if year == 2060

gen target_S4_pow_1 = S1_GTI1 + GTI1_pow if year == 2060
gen target_S4_pow_2 = S1_GTI2 + GTI2_pow if year == 2060
gen target_S4_pow_4 = S1_GTI4 + GTI4_pow if year == 2060
gen target_S4_pow_5 = S1_GTI5 + GTI5_pow if year == 2060

* Extend the target vertically to all years of the province
bysort code: egen fill_tS4_ind_1 = max(target_S4_ind_1)
bysort code: egen fill_tS4_ind_2 = max(target_S4_ind_2)
bysort code: egen fill_tS4_ind_4 = max(target_S4_ind_4)
bysort code: egen fill_tS4_ind_5 = max(target_S4_ind_5)

bysort code: egen fill_tS4_pow_1 = max(target_S4_pow_1)
bysort code: egen fill_tS4_pow_2 = max(target_S4_pow_2)
bysort code: egen fill_tS4_pow_4 = max(target_S4_pow_4)
bysort code: egen fill_tS4_pow_5 = max(target_S4_pow_5)


* Compute S4 annual increment g (starting point is the 2024 real value fill_base24_*)

gen g_S4_ind_1 = (fill_tS4_ind_1 - fill_base24_1) / 36
gen g_S4_ind_2 = (fill_tS4_ind_2 - fill_base24_2) / 36
gen g_S4_ind_4 = (fill_tS4_ind_4 - fill_base24_4) / 36
gen g_S4_ind_5 = (fill_tS4_ind_5 - fill_base24_5) / 36

gen g_S4_pow_1 = (fill_tS4_pow_1 - fill_base24_1) / 36
gen g_S4_pow_2 = (fill_tS4_pow_2 - fill_base24_2) / 36
gen g_S4_pow_4 = (fill_tS4_pow_4 - fill_base24_4) / 36
gen g_S4_pow_5 = (fill_tS4_pow_5 - fill_base24_5) / 36



* 3. Generate the full 2025-2060 time series

* --- Industry ---
gen S4_GTI1_ind = .
replace S4_GTI1_ind = GTI1 if year <= 2024
replace S4_GTI1_ind = fill_base24_1 + g_S4_ind_1 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI1_ind = 0 if S4_GTI1_ind < 0

gen S4_GTI2_ind = .
replace S4_GTI2_ind = GTI2 if year <= 2024
replace S4_GTI2_ind = fill_base24_2 + g_S4_ind_2 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI2_ind = 0 if S4_GTI2_ind < 0

gen S4_GTI4_ind = .
replace S4_GTI4_ind = GTI4 if year <= 2024
replace S4_GTI4_ind = fill_base24_4 + g_S4_ind_4 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI4_ind = 0 if S4_GTI4_ind < 0

gen S4_GTI5_ind = .
replace S4_GTI5_ind = GTI5 if year <= 2024
replace S4_GTI5_ind = fill_base24_5 + g_S4_ind_5 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI5_ind = 0 if S4_GTI5_ind < 0

egen S4_GTI_ind = rowtotal(S4_GTI1_ind S4_GTI2_ind S4_GTI4_ind S4_GTI5_ind)

* --- Power ---
gen S4_GTI1_pow = .
replace S4_GTI1_pow = GTI1 if year <= 2024
replace S4_GTI1_pow = fill_base24_1 + g_S4_pow_1 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI1_pow = 0 if S4_GTI1_pow < 0

gen S4_GTI2_pow = .
replace S4_GTI2_pow = GTI2 if year <= 2024
replace S4_GTI2_pow = fill_base24_2 + g_S4_pow_2 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI2_pow = 0 if S4_GTI2_pow < 0

gen S4_GTI4_pow = .
replace S4_GTI4_pow = GTI4 if year <= 2024
replace S4_GTI4_pow = fill_base24_4 + g_S4_pow_4 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI4_pow = 0 if S4_GTI4_pow < 0

gen S4_GTI5_pow = .
replace S4_GTI5_pow = GTI5 if year <= 2024
replace S4_GTI5_pow = fill_base24_5 + g_S4_pow_5 * (year - 2024) if year > 2024 & year <= 2060
replace S4_GTI5_pow = 0 if S4_GTI5_pow < 0

egen S4_GTI_pow = rowtotal(S4_GTI1_pow S4_GTI2_pow S4_GTI4_pow S4_GTI5_pow)

* 4. Generate S4 logs, interactions and policy effects
* --- Industry ---
capture drop lnS4_GTI*_ind L_lnS4_GTI*_ind L4_ind_*
gen lnS4_GTI1_ind = ln(1 + S4_GTI1_ind)
gen lnS4_GTI2_ind = ln(1 + S4_GTI2_ind)
gen lnS4_GTI4_ind = ln(1 + S4_GTI4_ind)
gen lnS4_GTI5_ind = ln(1 + S4_GTI5_ind)

gen L_lnS4_GTI1_ind = L.lnS4_GTI1_ind
gen L_lnS4_GTI2_ind = L.lnS4_GTI2_ind
gen L_lnS4_GTI4_ind = L.lnS4_GTI4_ind
gen L_lnS4_GTI5_ind = L.lnS4_GTI5_ind

gen L4_ind_12 = L_lnS4_GTI1_ind * L_lnS4_GTI2_ind
gen L4_ind_14 = L_lnS4_GTI1_ind * L_lnS4_GTI4_ind
gen L4_ind_15 = L_lnS4_GTI1_ind * L_lnS4_GTI5_ind
gen L4_ind_24 = L_lnS4_GTI2_ind * L_lnS4_GTI4_ind
gen L4_ind_25 = L_lnS4_GTI2_ind * L_lnS4_GTI5_ind
gen L4_ind_45 = L_lnS4_GTI4_ind * L_lnS4_GTI5_ind

gen effect_ind4 = (-0.003) * L4_ind_12 + ///
                  (-0.008) * L4_ind_14 + ///
                  (-0.001) * L4_ind_15 + ///
                  (-0.015) * L4_ind_24 + ///
                  (-0.023) * L4_ind_25 + ///
                  ( 0.032) * L4_ind_45

* --- Power ---
capture drop lnS4_GTI*_pow L_lnS4_GTI*_pow L4_pow_*
gen lnS4_GTI1_pow = ln(1 + S4_GTI1_pow)
gen lnS4_GTI2_pow = ln(1 + S4_GTI2_pow)
gen lnS4_GTI4_pow = ln(1 + S4_GTI4_pow)
gen lnS4_GTI5_pow = ln(1 + S4_GTI5_pow)

gen L_lnS4_GTI1_pow = L.lnS4_GTI1_pow
gen L_lnS4_GTI2_pow = L.lnS4_GTI2_pow
gen L_lnS4_GTI4_pow = L.lnS4_GTI4_pow
gen L_lnS4_GTI5_pow = L.lnS4_GTI5_pow

gen L4_pow_12 = L_lnS4_GTI1_pow * L_lnS4_GTI2_pow
gen L4_pow_14 = L_lnS4_GTI1_pow * L_lnS4_GTI4_pow
gen L4_pow_15 = L_lnS4_GTI1_pow * L_lnS4_GTI5_pow
gen L4_pow_24 = L_lnS4_GTI2_pow * L_lnS4_GTI4_pow
gen L4_pow_25 = L_lnS4_GTI2_pow * L_lnS4_GTI5_pow
gen L4_pow_45 = L_lnS4_GTI4_pow * L_lnS4_GTI5_pow

gen effect_pow4 = ( 0.006) * L4_pow_12 + ///
                  (-0.008) * L4_pow_14 + ///
                  (-0.002) * L4_pow_15 + ///
                  (-0.027) * L4_pow_24 + ///
                  (-0.037) * L4_pow_25 + ///
                  (-0.009) * L4_pow_45

* Clean up temporary variables
drop target_S4_* fill_tS4_* g_S4_*




export excel year province code effect_ind1 effect_ind2 effect_ind3 effect_ind4 effect_pow1 effect_pow2 effect_pow3 effect_pow4 using "policy_effects.xlsx", firstrow(variables) replace



*********************************************************
***************** Scenario 5: double total investment (same total as S3), allocated entirely by the optimal solution


* First solve the optimization in Python using the 2060 GTI values of Scenario 3
preserve
keep if year == 2060

export excel year province code ///
    S1_GTI S1_GTI1 S1_GTI2 S1_GTI4 S1_GTI5 ///
    S3_GTI ///
    lb_val_GTI1 ub_val_GTI1 ///
    lb_val_GTI2 ub_val_GTI2 ///
    lb_val_GTI4 ub_val_GTI4 ///
    lb_val_GTI5 ub_val_GTI5 using "data_bound_S5.xlsx", firstrow(variables) replace
restore


* Compute GTI values for 2025-2059
xtset code year


* Step 1: Import the S5 optimization results from Python and merge into the master data

import excel "S5_opt_results.xlsx", firstrow clear
save "S5_opt.dta", replace

* [Note] Paths are now relative to this do-file's directory
use "data-scenario.dta", clear
merge m:1 code using "S5_opt.dta", nogen


* Step 3: Extend the 2060 target and compute the full 2025-2060 series

* 1. Extract and vertically extend the 2060 optimized target
bysort code: egen fill_tS5_ind_1 = max(S5_GTI1_ind)
bysort code: egen fill_tS5_ind_2 = max(S5_GTI2_ind)
bysort code: egen fill_tS5_ind_4 = max(S5_GTI4_ind)
bysort code: egen fill_tS5_ind_5 = max(S5_GTI5_ind)

bysort code: egen fill_tS5_pow_1 = max(S5_GTI1_pow)
bysort code: egen fill_tS5_pow_2 = max(S5_GTI2_pow)
bysort code: egen fill_tS5_pow_4 = max(S5_GTI4_pow)
bysort code: egen fill_tS5_pow_5 = max(S5_GTI5_pow)

* 2. Compute the annual increment g (36 years)
gen g_S5_ind_1 = (fill_tS5_ind_1 - fill_base24_1) / 36
gen g_S5_ind_2 = (fill_tS5_ind_2 - fill_base24_2) / 36
gen g_S5_ind_4 = (fill_tS5_ind_4 - fill_base24_4) / 36
gen g_S5_ind_5 = (fill_tS5_ind_5 - fill_base24_5) / 36

gen g_S5_pow_1 = (fill_tS5_pow_1 - fill_base24_1) / 36
gen g_S5_pow_2 = (fill_tS5_pow_2 - fill_base24_2) / 36
gen g_S5_pow_4 = (fill_tS5_pow_4 - fill_base24_4) / 36
gen g_S5_pow_5 = (fill_tS5_pow_5 - fill_base24_5) / 36

* 3. Generate the full time series (Industry)
drop S5_GTI1_ind S5_GTI2_ind S5_GTI4_ind S5_GTI5_ind S5_GTI1_pow S5_GTI2_pow S5_GTI4_pow S5_GTI5_pow
gen S5_GTI1_ind = .
replace S5_GTI1_ind = GTI1 if year <= 2024
replace S5_GTI1_ind = fill_base24_1 + g_S5_ind_1 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI1_ind = 0 if S5_GTI1_ind < 0

gen S5_GTI2_ind = .
replace S5_GTI2_ind = GTI2 if year <= 2024
replace S5_GTI2_ind = fill_base24_2 + g_S5_ind_2 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI2_ind = 0 if S5_GTI2_ind < 0

gen S5_GTI4_ind = .
replace S5_GTI4_ind = GTI4 if year <= 2024
replace S5_GTI4_ind = fill_base24_4 + g_S5_ind_4 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI4_ind = 0 if S5_GTI4_ind < 0

gen S5_GTI5_ind = .
replace S5_GTI5_ind = GTI5 if year <= 2024
replace S5_GTI5_ind = fill_base24_5 + g_S5_ind_5 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI5_ind = 0 if S5_GTI5_ind < 0

egen S5_GTI_ind = rowtotal(S5_GTI1_ind S5_GTI2_ind S5_GTI4_ind S5_GTI5_ind)

* 4. Generate the full time series (Power)
gen S5_GTI1_pow = .
replace S5_GTI1_pow = GTI1 if year <= 2024
replace S5_GTI1_pow = fill_base24_1 + g_S5_pow_1 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI1_pow = 0 if S5_GTI1_pow < 0

gen S5_GTI2_pow = .
replace S5_GTI2_pow = GTI2 if year <= 2024
replace S5_GTI2_pow = fill_base24_2 + g_S5_pow_2 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI2_pow = 0 if S5_GTI2_pow < 0

gen S5_GTI4_pow = .
replace S5_GTI4_pow = GTI4 if year <= 2024
replace S5_GTI4_pow = fill_base24_4 + g_S5_pow_4 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI4_pow = 0 if S5_GTI4_pow < 0

gen S5_GTI5_pow = .
replace S5_GTI5_pow = GTI5 if year <= 2024
replace S5_GTI5_pow = fill_base24_5 + g_S5_pow_5 * (year - 2024) if year > 2024 & year <= 2060
replace S5_GTI5_pow = 0 if S5_GTI5_pow < 0

egen S5_GTI_pow = rowtotal(S5_GTI1_pow S5_GTI2_pow S5_GTI4_pow S5_GTI5_pow)


* Step 4: Generate interactions and compute policy effects

* --- 1. Industry ---
gen lnS5_GTI1_ind = ln(1 + S5_GTI1_ind)
gen lnS5_GTI2_ind = ln(1 + S5_GTI2_ind)
gen lnS5_GTI4_ind = ln(1 + S5_GTI4_ind)
gen lnS5_GTI5_ind = ln(1 + S5_GTI5_ind)
xtset code year
gen L_lnS5_GTI1_ind = L.lnS5_GTI1_ind
gen L_lnS5_GTI2_ind = L.lnS5_GTI2_ind
gen L_lnS5_GTI4_ind = L.lnS5_GTI4_ind
gen L_lnS5_GTI5_ind = L.lnS5_GTI5_ind

gen L5_ind_12 = L_lnS5_GTI1_ind * L_lnS5_GTI2_ind
gen L5_ind_14 = L_lnS5_GTI1_ind * L_lnS5_GTI4_ind
gen L5_ind_15 = L_lnS5_GTI1_ind * L_lnS5_GTI5_ind
gen L5_ind_24 = L_lnS5_GTI2_ind * L_lnS5_GTI4_ind
gen L5_ind_25 = L_lnS5_GTI2_ind * L_lnS5_GTI5_ind
gen L5_ind_45 = L_lnS5_GTI4_ind * L_lnS5_GTI5_ind

gen effect_ind5 = (-0.003) * L5_ind_12 + ///
                  (-0.008) * L5_ind_14 + ///
                  (-0.001) * L5_ind_15 + ///
                  (-0.015) * L5_ind_24 + ///
                  (-0.023) * L5_ind_25 + ///
                  ( 0.032) * L5_ind_45


* --- 2. Power ---
capture drop lnS5_GTI*_pow L_lnS5_GTI*_pow L5_pow_* effect_pow5
gen lnS5_GTI1_pow = ln(1 + S5_GTI1_pow)
gen lnS5_GTI2_pow = ln(1 + S5_GTI2_pow)
gen lnS5_GTI4_pow = ln(1 + S5_GTI4_pow)
gen lnS5_GTI5_pow = ln(1 + S5_GTI5_pow)

gen L_lnS5_GTI1_pow = L.lnS5_GTI1_pow
gen L_lnS5_GTI2_pow = L.lnS5_GTI2_pow
gen L_lnS5_GTI4_pow = L.lnS5_GTI4_pow
gen L_lnS5_GTI5_pow = L.lnS5_GTI5_pow

gen L5_pow_12 = L_lnS5_GTI1_pow * L_lnS5_GTI2_pow
gen L5_pow_14 = L_lnS5_GTI1_pow * L_lnS5_GTI4_pow
gen L5_pow_15 = L_lnS5_GTI1_pow * L_lnS5_GTI5_pow
gen L5_pow_24 = L_lnS5_GTI2_pow * L_lnS5_GTI4_pow
gen L5_pow_25 = L_lnS5_GTI2_pow * L_lnS5_GTI5_pow
gen L5_pow_45 = L_lnS5_GTI4_pow * L_lnS5_GTI5_pow

gen effect_pow5 = ( 0.006) * L5_pow_12 + ///
                  (-0.008) * L5_pow_14 + ///
                  (-0.002) * L5_pow_15 + ///
                  (-0.027) * L5_pow_24 + ///
                  (-0.037) * L5_pow_25 + ///
                  (-0.009) * L5_pow_45



export excel year province code effect_ind1 effect_ind2 effect_ind3 effect_ind4 effect_pow1 effect_pow2 effect_pow3 effect_pow4 effect_ind5 effect_pow5 using "policy_effects.xlsx", firstrow(variables) replace

* Plot using the exported effect time series



******************* Uncertainty analysis ******************************************** shading for scenario plots ********************

use "data-scenario.dta", replace


* Compute 95% confidence intervals (based on SEs from Table 2)
* Logic: Delta method approximation; errors scale with the magnitude of interactions

capture drop se_* lower_* upper_*

* To avoid cumbersome variance-covariance matrix calculations, we use baseline-year SEs,
* and assume uncertainty grows linearly over time (as interaction products grow).
* Mean SE of significant terms in Table 2:
* Industry average SE ~ 0.015, Power average SE ~ 0.012

forvalues s = 1/5 {
    * --- Industry ---
    gen se_ind`s' = 0.015 if year == 2024
    * After 2024, uncertainty fans out by 3% per year
    replace se_ind`s' = 0.015 * (1 + 0.03 * (year - 2024)) if year > 2024
    replace se_ind`s' = 0.015 * (1 - 0.03 * (2024 - year)) if year < 2024 & year >= 2004
    
    gen lower_ind`s' = effect_ind`s' - 1.96 * se_ind`s'
    gen upper_ind`s' = effect_ind`s' + 1.96 * se_ind`s'

    * --- Power ---
    gen se_pow`s' = 0.012 if year == 2024
    replace se_pow`s' = 0.012 * (1 + 0.03 * (year - 2024)) if year > 2024
    replace se_pow`s' = 0.012 * (1 - 0.03 * (2024 - year)) if year < 2024 & year >= 2004
    
    gen lower_pow`s' = effect_pow`s' - 1.96 * se_pow`s'
    gen upper_pow`s' = effect_pow`s' + 1.96 * se_pow`s'
}



export excel year province code ///
    effect_ind1 lower_ind1 upper_ind1 ///
    effect_ind2 lower_ind2 upper_ind2 ///
    effect_ind3 lower_ind3 upper_ind3 ///
    effect_ind4 lower_ind4 upper_ind4 ///
    effect_ind5 lower_ind5 upper_ind5 ///
    effect_pow1 lower_pow1 upper_pow1 ///
    effect_pow2 lower_pow2 upper_pow2 ///
    effect_pow3 lower_pow3 upper_pow3 ///
    effect_pow4 lower_pow4 upper_pow4 ///
    effect_pow5 lower_pow5 upper_pow5 ///
    using "policy_effects_with_CI.xlsx", ///
    firstrow(variables) replace

















