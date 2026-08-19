*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

* Adapted from STAT6250-01_w17-team-0_project1_data_analysis_by_GG.sas.
The original script pulls in FRPM1516_analytic_file via a %include of the
sibling data-preparation file, using an OS-conditional path
(%sysget(SAS_EXECFILEPATH) on Windows, ~/team-0_project1/... otherwise) that
only resolves on the author's own machine. This bundle inlines the same
analytic-dataset build (same PROC FORMAT bins, same retain/keep DATA step)
against a small real-data excerpt so the three research-question analyses
below run exactly as authored, with the ODS-destination picker macro kept
byte-for-byte.;

* create output formats (same bins as the original data-preparation file);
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

* inline stand-in for FRPM1516_raw -- same real CDE FRPM excerpt as
jenner-check/t001_data_preparation/script.sas;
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
;
run;

* build analytic dataset -- same retain/keep DATA step as the original
data-preparation file;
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


* macro to set output destination (unmodified from the original script);
%macro setOutputDestination(destination);
    ods _all_ close;
    %if
        %upcase(&destination.) = HTML
    %then
        %do;
            ods html;
        %end;
    %else %if
        %upcase(&destination.) = LISTING
    %then
        %do;
            ods listing;
        %end;
    %else %if
        %upcase(&destination.) = PDF
    %then
        %do;
            ods pdf;
        %end;
    %else %if
        %upcase(&destination.) = RTF
    %then
        %do;
            ods rtf;
        %end;
    %else %if
        %upcase(&destination.) = EXCEL
    %then
        %do;
            ods excel;
        %end;
%mend;


*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;
title1
"Research Question: What are the top twenty districts with the highest mean values of Percent Eligible FRPM for K-12?"
;
title2
"Rationale: This should help identify the school districts in the most need of outreach based upon child poverty levels."
;
footnote1
"Based on the above output, 9 schools have 100% of their students eligible for free/reduced-price meals under the National School Lunch Program."
;
footnote2
"Moreover, we can see that virtually all of the top 20 schools appear to be elementary schools, suggesting increasing early childhood poverty."
;
footnote3
"Further analysis to look for geographic patterns is clearly warrented, given such high mean percentages of early childhood poverty."
;
*
Methodology: Use PROC MEANS to compute the mean of Percent_Eligible_FRPM_K12
for District_Name, and output the results to a temportatry dataset. Use PROC
SORT extract and sort just the means the temporary dateset, and use PROC PRINT
to print just the first twenty observations from the temporary dataset.
;
proc means
        mean
        noprint
        data=FRPM1516_analytic_file
    ;
    class District_Name;
    var Percent_Eligible_FRPM_K12;
    output out=FRPM1516_analytic_file_temp;
run;

proc sort data=FRPM1516_analytic_file_temp(where=(_STAT_="MEAN"));
    by descending Percent_Eligible_FRPM_K12;
run;

proc print noobs data=FRPM1516_analytic_file_temp(obs=20);
    id District_Name;
    var Percent_Eligible_FRPM_K12;
run;
title;
footnote;


*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;
title1
"Research Question: How does the distribution of Percent Eligible FRPM for K-12 for charter schools compare to that of non-charter schools?"
;
title2
"Rationale: This would help inform whether outreach based upon child poverty levels should be provided to charter schools."
;
footnote1
"Based on the above output, the distribution of percentage eligible for free/reduced-price meals under the National School Lunch Program appears to be roughly the same for Charter and Non-charter Schools."
;
footnote2
"However, Charter schools do appear to have slighly lower childhood poverty rates, overall, given the smaller first and second quartiles."
;
footnote3
"In addition, more analysis is needed for the group with value 'N/A', which has a significanly reduced child poverty distribution."
;
*
Methodology: Compute five-number summaries by charter-school indicator variable.
;
proc means
        min q1 median q3 max
        data=FRPM1516_analytic_file
    ;
    class Charter_School;
    var Percent_Eligible_FRPM_K12;
run;
title;
footnote;


*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;
title1
"Research Question: Can Enrollment for K-12 be used to predict Percent Eligible FRPM for K-12?"
;
title2
"Rationale: This would help determine whether outreach based upon child poverty levels should be provided to smaller schools. E.g., if enrollment is highly correlated with FRPM rate, then only larger schools would tend to have high child poverty rates."
;
footnote1
"Based on the above output, there's no clear inferential pattern for predicting the percentage eligible for free/reduced-price meals under the National School Lunch Program based on school enrollment since cell counts don't tend to follow trends for increasing or decreasing consistently."
;
footnote2
"However, this is an incredibly course analysis since only quartiles are used, so a follow-up analysis using a more sensitive instrument (like beta regression) might find useful correlations."
;
*
Methodology: Use proc freq to cross-tabulate bins, which were based on proc
means output for the five-number summary of each variable.

Notes: A possible follow-up to this approach could use an inferential
statistical technique like beta regression.
;
proc freq data=FRPM1516_analytic_file;
    table
         Enrollment_K12
        *Percent_Eligible_FRPM_K12
        / missing norow nocol nopercent
    ;
    format
        Enrollment_K12 Enrollment_K12_bins.
        Percent_Eligible_FRPM_K12 Percent_Eligible_FRPM_K12_bins.
    ;
run;
title;
footnote;

* set output destination back to default HTML output;
%setOutputDestination(html)
