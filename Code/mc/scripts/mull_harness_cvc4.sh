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
    a_result=`timeout 5s cvc4_mull/build/bin/cvc4 --check-models --incremental --strings-exp --produce-models -q ${a_input}'/'${test_suite}'/'${file} 2>/dev/null`
    b_result=`timeout 5s cvc4_mull/build/bin/cvc4 --check-models --incremental --strings-exp --produce-models -q ${b_input}'/'${test_suite}'/'${file} 2>/dev/null`

    echo "a_result: ${a_result}"
    echo "b_result: ${b_result}"

    # Some formulas take too long time to query, and would return "unknown" instead of "sat" or "unsat", so we ignore them
    if [[ ${a_result} =~ "unknown" ]] || [[ ${b_result} =~ "unknown" ]]; then
        echo "Timeout!"
        continue
    fi

    # Check whether two results comply with the oracle
    if [[ ${method} == "sae" ]]; then
        if [[ ${a_result} =~ $'unsat' ]] && [[ ${b_result} =~ $'sat' ]] && [[ ${b_result} != *'unsat'* ]]; then
            exit 1
        elif [[ ${a_result} =~ $'sat' ]] && [[ ${b_result} =~ $'unsat' ]] && [[ ${a_result} != *'unsat'* ]]; then
            exit 1
        else
            continue
        fi
    else
        if [[ ${a_result} =~ $'sat\nsat' ]] && [[ ${b_result} =~ $'unsat' ]] && [[ ${a_result} != *'unsat'* ]]; then
            exit 1
        elif [[ ${a_result} =~ $'unsat\nunsat' ]] && [[ ${b_result} =~ $'sat' ]] && [[ ${b_result} != *'unsat'* ]]; then
            exit 1
        else
            continue
        fi
    fi
done