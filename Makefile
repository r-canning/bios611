SHELL := /bin/bash -l

.DEFAULT_GOAL := report.html

.PHONY: clean

#data dictionary
data/dict_sub.RDS: rawdata/CollegeScorecardDataDictionary.xlsx\
 pgm/variable.R
	Rscript pgm/variable.R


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

#derive variables and make analysis dataset
data/ipeds_fin.RDS: data/ipeds_state_na_rm.RDS\
 pgm/ipeds_derive.R
	Rscript pgm/ipeds_derive.R
	
#generate descriptive figures
figures/plot1.png figures/box1.png figures/box2.png: data/ipeds_fin.RDS\
 pgm/descriptive_figs.R
	Rscript pgm/descriptive_figs.R

#create complete case regression analysis dataset
data/ipeds_cc.RDS: data/ipeds_fin.RDS\
 pgm/regression_completecase.R
	Rscript pgm/regression_completecase.R
	
#perform regression and output model results
results/regression_models.rds: data/ipeds_cc.RDS\
 pgm/regression.R
	Rscript pgm/regression.R
	
#generate prediction figure
figures/regression.png: data/ipeds_cc.RDS\
 pgm/regression_figure.R results/regression_models.rds
	Rscript pgm/regression_figure.R
	
#generate PCA figure
figures/pca1.png: data/ipeds_fin.RDS\
 pgm/pca_prep.R pgm/pca.R
	Rscript pgm/pca.R

#generate clustering results
results/cluster_profiles_summary.rds figures/cluster_box.png figures/interactive_cluster.html: data/ipeds_fin.RDS\
 pgm/pca_prep.R pgm/clustering.R
	Rscript pgm/clustering.R
	
#generate top loading results
figures/loadings.png: data/ipeds_fin.RDS\
 pgm/pca_prep.R pgm/top_loadings.R
	Rscript pgm/top_loadings.R	
	
#generate interactive map
figures/map_ggplotly.rds: data/ipeds_fin.RDS\
 data/ipeds_state.RDS pgm/map_data.R pgm/map_1.R
	Rscript pgm/map_1.R	
	
#generate quarto report
report.html: report.qmd figures/box1.png\
 figures/box2.png figures/plot1.png figures/regression.png\
 figures/loadings.png figures/pca1.png\
 figures/interactive_cluster.html\
 results/cluster_profiles_summary.rds\
 figures/map_ggplotly.rds\
 results/regression_models.rds
	quarto render report.qmd --to html
	
clean:
	rm -rf data/* figures/* results/*
	rm -rf report.html report_files