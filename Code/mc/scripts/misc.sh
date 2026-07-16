#!/bin/bash

# Check the number of lines in the output files
grep -H lines: json/duckdb/*/diff/*.sum
grep -H lines: json/duckdb/*/cov/*.sum
grep -H "Surviving mutants" json/duckdb/*/mutation/*.sum

# Check the a test case killed by the mutant
select * from mutant where filename = '/app/sqlite_mull/sqlite3.c' AND status <> 2 limit 1;


# Generate html code coverage report for duckdb
gcovr -a ../1.log/23.sql.json -r /app/duckdb/ -s --html-nested 23.html


# Extract the used time
grep -H "" json/duckdb/*/raw_cov_time.txt 
grep -H "" json/duckdb/*/cov/sum_cov_time.txt 
grep -H "" json/duckdb/*/diff/diff_cov_time.txt 
grep -H "" json/duckdb/*/mutation/mutation_time.txt


# SQLite html gcov file is too big to be loaded in browser, so we convert it to text by w3m
for file in $(ls *sql.json.sqlite3.c.7b6980e3c614eef80be63d412a46cd68.html)
do
  echo $file
  w3m -dump > ${file}.txt ${file}
  #gcovr -a database0/${file} -r /app/sqlite/ --html-nested ${file}.html
done