*******************************************************
* Guillermo Mc Naught, Gerardo Esquivel
* El Colegio de México
* bootstrap_dfl.do
* Bootstrap DFL
*******************************************************

version 17.0
set more off
clear all

capture mkdir "C:\Users\Lic. Guillermo\Desktop\Bootstrap"
cd "C:\Users\Lic. Guillermo\Desktop\Bootstrap" 
display as text "📁 Working dir: " c(pwd)

use "DFL_ENOE.dta", clear                  

confirm variable prom_ing_x_hrs
confirm variable factor
confirm variable new_factor
confirm variable year

drop if missing(year, prom_ing_x_hrs, factor, new_factor)
drop if factor<=0 | new_factor<=0
keep if inlist(year,2018,2024)
count
assert r(N) > 0

log using "bootstrap_formal_log.txt", replace text

local R = 1000  

display as text "🚀 Iniciando bootstrap con `R' repeticiones..."

timer clear 1
timer on 1

bootstrap ///
    r(gini_real) r(gini_cf) r(delta_gini) ///
    r(palma_real) r(palma_cf) r(delta_palma) ///
    r(p90p10_real) r(p90p10_cf) r(delta_p90p10) ///
    r(p50p10_real) r(p50p10_cf) r(delta_p50p10), ///
    reps(`R') seed(98765) ///
    strata(year) ///
    saving("bootstrap_results_formal.dta", replace every(25)) ///
    dots(1) : dfl_stats

timer off 1
timer list 1


capture ssc install estout, replace

preserve
use "bootstrap_results_formal.dta", clear
export excel using "bootstrap_results_formal.xlsx", firstrow(variables) replace
restore


estimates store DFL
esttab DFL, cells("b(fmt(3)) se(par fmt(3))") ///
    nonumber nomtitle noobs label ///
    title("DFL Bootstrap (2018 vs 2024) — sin clusters") ///
    booktabs tex replace ///
    file("bootstrap_formal_table.tex")

log close

