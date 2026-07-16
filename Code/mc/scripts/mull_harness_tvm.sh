#!/usr/bin/env bash

# read configuration
source <(grep = configure.ini)

# read arguments
if [ $# -ne 2 ]; then
    echo "Usage: $0 <input_folder> <test_suite>"
    exit 1
fi
input=$1
test_suite=$2


a_input="${input}/a"
b_input="${input}/b"


# check if input file exists
if [ ! -d ${a_input} ]; then
    echo "${a_input} does not exist!"
    exit 1
fi
if [ ! -d ${b_input} ]; then
    echo "${b_input} does not exist!"
    exit 1
fi


# traverse the folder and run each test case
for file in `ls ${a_input}/${test_suite}`
do
    echo "Running test case: $file"
    # Retrieve the results, pick the lines after the mark, and sort them to avoid the order difference due to ambiguous queries
    python3 ${a_input}'/'${test_suite}'/'${file} >/dev/null 2>&1
    a_result=$?
    python3 ${b_input}'/'${test_suite}'/'${file} >/dev/null 2>&1
    b_result=$?

    echo "a_result: ${a_result}"
    echo "b_result: ${b_result}"

    # Check whether two results are equal
    if [[ ${a_result} == ${b_result} ]]; then
        continue
    else
        exit 1
    fi
done