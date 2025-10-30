# Wage inequality in Mexico (2018–2024)

This repository contains the processed Stata scripts used in the paper:
"Counterfactual Evaluation of Wage Distribution in Mexico: The Role of the Minimum Wage in Reducing Inequality (2018–2024)."

## Files
- dfl_stats.do → Stata program implementing the DFL reweighting
- bootstrap_dfl.do → Bootstrap procedure for inequality measures
- Due to size constraints, the dataset (DFL_ENOE.dta) is available upon reasonable request.

## How to reproduce
Run in Stata:
use "DFL_invertido.dta", clear  
do "bootstrap_dfl.do"

## Data source
Based on ENOE microdata (INEGI, 2018–2024). Processed and harmonized by the authors.
