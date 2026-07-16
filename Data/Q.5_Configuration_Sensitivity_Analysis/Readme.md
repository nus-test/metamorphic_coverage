# Introduction
This folder includes the detailed results in Q5. Configuration Sensitivity Analysis


## table7.xlsx
Each sheet includes the data for a tested program, and each row represents a run of a metric on a metamorphic testing method.
* Method: the evaluated metamorphic testing method.
* Run: the unique id to distinguish 10 repeated runs.
* Line Coverage: the result for branch coverage.
    * MC: the result for metamorphic coverage based on branch coverage.
    * Branch: the result for branch coverage.
    * Avg MC: the average value of MC based on branch coverage.
    * Avg Branch: the average value of branch coverage.
* Function Coverage: the result for function coverage.
    * MC: the result for metamorphic coverage based on function coverage.
    * Function: the result for function coverage.
    * Avg MC: the average value of MC based on function coverage.
    * Avg Branch: the average value of function coverage.

The `table7` sheet includes the average branch/function coverage and MC. We calculate the values of their CV (Coefficient of Variant) as shown in table 7 of the paper.


## table8.xlsx

* Program: the tested program.
* Method: the tested metamorphic testing method.
* Size 50: the metric results for evaluating test suites of size 50.
    * Line Coverage: the result of line coverage.
    * MC: the result of MC.
    * CV (LC): the CV (Coefficient of Variant) of line coverage that is included in table 8 of the paper.
    * CV (MC): the CV (Coefficient of Variant) of MC that is included in table 8 of the paper.
* Size 100: the metric results for evaluating test suites of size 100.
    * Line Coverage: the result of line coverage.
    * MC: the result of MC.
    * CV (LC): the CV (Coefficient of Variant) of line coverage that is included in table 8 of the paper.
    * CV (MC): the CV (Coefficient of Variant) of MC that is included in table 8 of the paper.