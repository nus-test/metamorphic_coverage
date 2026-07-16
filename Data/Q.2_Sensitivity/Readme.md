# Introduction
This folder includes the detailed results in Q2. Sensitivity


## table4.xlsx
Each sheet includes the data for a tested program, and each row represents a run of a metric on a metamorphic testing method.
* Method: the evaluated metamorphic testing method.
* Run: the unique id to distinguish 10 repeated runs.
* Line Coverage: the result for line coverage.
* Average Line Coverage: the average number of line coverage across 10 runs.
* Killed Mutations: the number of killed mutations for evaluating mutation score.
* Average Mutation Score: the average mutation score across 10 runs by dividing the number of killed mutations to the number of total mutations. The concrete calculation formulas can be checked by clicking the cell.
* MC: the result for metamorphic coverage.
* Average MC: the average MC across 10 runs.

Table 4 in the paper only include the average values.


## table5.xlsx
The table includes the calcuation steps to derive table 5 from table 4.
* Program: the tested program.
* Method: the tested metamorphic testing method.
* Line Coverage: the result of line coverage, which is obtained from table 4.
* Mutation Score: the result of mutation score, which is obtained from table 4;
* MC: the result of MC, which is obtained from table 4.
* CV: the coefficient of variant of three metrics that are included in table 5.

