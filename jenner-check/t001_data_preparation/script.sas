*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* Adapted from STAT6250-01_w17-team-0_project1_data_preparation.sas.
This bundle keeps the repo's PROC FORMAT, PROC SORT (nodupkey) dedupe check,
and analytic-dataset-build DATA step byte-for-byte as authored. The only
substitution is the data-acquisition step: the original PROC HTTP download of
frpm1516-edited.xls (California Dept of Education FRPM School-Level Data,
http://www.cde.ca.gov/ds/sd/sd/documents/frpm1516.xls) is swapped for a small
inline DATALINES excerpt of the same real, public, school-level dataset,
carrying the same composite key (County_Code/District_Code/School_Code) and
the same four columns the analysis phase needs. Row 27 deliberately repeats
row 1's composite key, to exercise the same nodupkey duplicate check the
original script runs against the full download.;

* create output formats;
proc format;
    value Enrollment_K12_bins
        low-262="Q1 Enrollment"
        263-510="Q2 Enrollment"
        511-740="Q3 Enrollment"
        741-high="Q4 Enrollment"
    ;
    value Percent_Eligible_FRPM_K12_bins
        low-<.36="Q1 FRPM"
        .36-<.67="Q2 FRPM"
        .67-<.86="Q3 FRPM"
        .86-high="Q4 FRPM"
    ;
run;


* load raw FRPM dataset -- inline excerpt standing in for the PROC HTTP
download of frpm1516-edited.xls in the original script;
data FRPM1516_raw;
    infile datalines dsd dlm=' ' truncover;
    length District_Name $60 Charter_School $3;
    input
        County_Code : $2.
        District_Code : $5.
        School_Code : $7.
        District_Name : $quote60.
        Charter_School : $3.
        Enrollment_K12
        Percent_Eligible_FRPM_K12
    ;
    datalines;
19 10199 0121947 "Los Angeles County Office of Education" N 39 0.846154
19 64733 0126193 "Los Angeles Unified" Y 368 0.334239
34 67447 6034359 "San Juan Unified" N 950 0.330526
48 70573 6110241 "Vacaville Unified" N 899 0.308120
01 61259 6118640 "Oakland Unified" N 479 0.594990
19 64733 6017263 "Los Angeles Unified" Y 506 0.590909
49 70904 6052096 "Roseland" N 488 0.901639
19 64733 0117648 "Los Angeles Unified" Y 165 0.842424
44 69799 0117804 "Pajaro Valley Unified" Y 526 0.826996
42 69146 4230595 "Carpinteria Unified" N 24 0.750000
19 64733 0126185 "Los Angeles Unified" Y 226 0.933628
41 69062 4133716 "Sequoia Union High" N 2275 0.332308
57 72678 6060396 "Davis Joint Unified" N 731 0.147743
10 62166 1030279 "Fresno Unified" N 2639 0.567260
44 69799 4430245 "Pajaro Valley Unified" Y 50 0.860000
37 73551 3730694 "Carlsbad Unified" N 2459 0.178528
57 72694 0116996 "Washington Unified" N 841 0.800238
19 64733 1932821 "Los Angeles Unified" N 77 0.935065
43 10439 0131748 "Santa Clara County Office of Education" Y 84 0.666667
49 73882 6099246 "Cotati-Rohnert Park Unified" N 516 0.292636
37 68338 0101204 "San Diego Unified" Y 312 0.397436
19 65060 6023006 "Torrance Unified" N 727 0.222834
56 72454 6055008 "Fillmore Unified" N 481 0.656965
36 75044 0119107 "Hesperia Unified" N 873 0.498282
34 67447 0112169 "San Juan Unified" Y 1289 0.250582
19 64733 1938612 "Los Angeles Unified" Y 2441 0.611225
19 10199 0121947 "Los Angeles County Office of Education" N 39 0.846154
;
run;


* check raw FRPM dataset for duplicates with respect to its composite key;
proc sort
        nodupkey
        data=FRPM1516_raw
        dupout=FRPM1516_raw_dups
        out=_null_
    ;
    by
        County_Code
        District_Code
        School_Code
    ;
run;


* build analytic dataset from FRPM dataset with the least number of columns and
minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files;
data FRPM1516_analytic_file;
    retain
        Percent_Eligible_FRPM_K12
        District_Name
        Charter_School
        Enrollment_K12
    ;
    keep
        Percent_Eligible_FRPM_K12
        District_Name
        Charter_School
        Enrollment_K12
    ;
    set FRPM1516_raw;
run;

proc print data=FRPM1516_analytic_file;
run;

proc print data=FRPM1516_raw_dups;
run;
