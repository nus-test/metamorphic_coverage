# Introduction
This folder includes the detailed results in Q1. Effectiveness

#The meaning of the columns in the excel files

## table2.xlsx
Each row represents our analysis on a bug found by an existing metamorphic testing.
* Target: the tested program.
* Bug: the unique id to identify a bug in the corresponding bug-tracking systems.
* Bug-fix commit: the link to the fix of the bug.
* Overlapped: whether MC is overlapped with the bug fix.
* Overlapped Line: the source code location for the overlapped part.
* Reason for not overlapped: the detailed reason for not overlapping.

## figure2&table3.xlsx
Each row represents a node in figure 2.
* Target: the tested program.
* Metric: line coverage or metamorphic coverage.
* Bug: the number of bugs of this test set.
* Percentage: the metric number based on this set.

On the right side, the table includes the formula to calculate Pearson correlation coefficient, which corresponds to table 3.