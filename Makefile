SHELL := /bin/bash -l

.PHONY: clean

clean:
	rm -f data/*

#create list of available variables
data/dict_sub.RDS: rawdata/CollegeScorecardDataDictionary.xlsx\
 pgm/variable.R
	Rscript pgm/variable.R
	
#use 2025 data to subset to institutions of interest
data/unitid1.txt data/unitid2.txt data/unitid3.txt data/unitid4.txt:\
 rawdata/MERGED2025_26_PP.csv\
 pgm/ids.R
	Rscript pgm/ids.R

#subset 2024 data to available variables
#calculate in/out of state totals and percentages
data/ipeds_state.RDS: rawdata/ipedsData_11-11-2026---1.csv\
 rawdata/ipedsData_11-11-2026---2.csv\
 rawdata/ipedsData_11-11-2026---3.csv\
 rawdata/ipedsData_11-11-2026---4.csv\
 rawdata/ipedsData_11-25-2026---1.csv\
 rawdata/ipedsData_11-25-2026---2.csv\
 rawdata/ipedsData_11-25-2026---3.csv\
 rawdata/ipedsData_11-25-2026---4.csv\
 rawdata/ipedsData_11-26-2026---1.csv\
 rawdata/ipedsData_11-26-2026---2.csv\
 rawdata/ipedsData_11-26-2026---3.csv\
 rawdata/ipedsData_11-26-2026---4.csv\
 rawdata/MERGED2024_25_PP.csv\
 data/dict_sub.RDS\
 pgm/in_out_state_calc.R
	Rscript pgm/in_out_state_calc.R
	
#remove institutions and variables with high missing
data/ipeds_state_na_rm.RDS data/dict_sub2.RDS: data/ipeds_state.RDS\
 pgm/missing_remove.R
	Rscript pgm/missing_remove.R

#derive variables
data/ipeds_fin.RDS: data/ipeds_state_na_rm.RDS\
 pgm/ipeds_derive.R
	Rscript pgm/ipeds_derive.R
	
#generate descriptive figures
figures/plot1.png figures/box1.png: data/ipeds_fin.RDS\
 pgm/descriptive_figs.R
	Rscript pgm/descriptive_figs.R