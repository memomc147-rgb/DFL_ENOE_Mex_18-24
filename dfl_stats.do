*******************************************************
* Guillermo Mc Naught, Gerardo Esquivel
* El Colegio de México
* dfl_stats.do
* Programa DFL para el calculo de la desigualdad
*******************************************************

capture program drop dfl_stats
program define dfl_stats, rclass
    version 17.0


    tempfile work
    quietly save `work', replace

    use `work', clear
    keep prom_ing_x_hrs factor new_factor year
    keep if inlist(year,2018,2024)
    drop if missing(prom_ing_x_hrs, factor, new_factor, year)
    drop if factor<=0 | new_factor<=0

    quietly ineqdeco prom_ing_x_hrs [aw=factor] if year==2024
    scalar gini_real = r(gini)
    quietly ineqdeco prom_ing_x_hrs [aw=new_factor] if year==2018
    scalar gini_cf   = r(gini)

    tempfile tmp_real tmp_cf
    preserve
        keep if year==2024
        xtile decil = prom_ing_x_hrs [aw=factor], nq(10)
        collapse (mean) prom_ing_x_hrs [aw=factor], by(decil)
        rename prom_ing_x_hrs real_dec
        save `tmp_real', replace
    restore

    preserve
        keep if year==2018
        xtile decil = prom_ing_x_hrs [aw=new_factor], nq(10)
        collapse (mean) prom_ing_x_hrs [aw=new_factor], by(decil)
        rename prom_ing_x_hrs cf_dec
        save `tmp_cf', replace
    restore

    use `tmp_real', clear
    merge 1:1 decil using `tmp_cf', nogen

    quietly summarize cf_dec if inrange(decil,1,4), meanonly
    scalar s14_cf = r(sum)
    quietly summarize cf_dec if decil==10, meanonly
    scalar palma_cf = r(mean) / s14_cf

    quietly summarize real_dec if inrange(decil,1,4), meanonly
    scalar s14_real = r(sum)
    quietly summarize real_dec if decil==10, meanonly
    scalar palma_real = r(mean) / s14_real

    quietly summarize cf_dec if decil==5, meanonly
    scalar p50_cf = r(mean)
    quietly summarize cf_dec if decil==1, meanonly
    scalar p10_cf = r(mean)
    quietly summarize cf_dec if decil==9, meanonly
    scalar p90_cf = r(mean)
    scalar p50p10_cf = p50_cf / p10_cf
    scalar p90p10_cf = p90_cf / p10_cf

    quietly summarize real_dec if decil==5, meanonly
    scalar p50_real = r(mean)
    quietly summarize real_dec if decil==1, meanonly
    scalar p10_real = r(mean)
    quietly summarize real_dec if decil==9, meanonly
    scalar p90_real = r(mean)
    scalar p50p10_real = p50_real / p10_real
    scalar p90p10_real = p90_real / p10_real

    scalar delta_gini    = gini_cf    - gini_real
    scalar delta_palma   = palma_cf   - palma_real
    scalar delta_p90p10  = p90p10_cf  - p90p10_real
    scalar delta_p50p10  = p50p10_cf  - p50p10_real

    return scalar gini_real    = gini_real
    return scalar gini_cf      = gini_cf
    return scalar palma_real   = palma_real
    return scalar palma_cf     = palma_cf
    return scalar p90p10_real  = p90p10_real
    return scalar p90p10_cf    = p90p10_cf
    return scalar p50p10_real  = p50p10_real
    return scalar p50p10_cf    = p50p10_cf
    return scalar delta_gini   = delta_gini
    return scalar delta_palma  = delta_palma
    return scalar delta_p90p10 = delta_p90p10
    return scalar delta_p50p10 = delta_p50p10

    use `work', clear
end


capture which ineqdeco
if _rc ssc install ineqdeco, replace


