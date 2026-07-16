#!/usr/bin/env bash

re_float='^-?[0-9]+([.][0-9]+)?$' 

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
    a_result=`${mutation_binary_path} -csv < ${a_input}'/'${test_suite}'/'${file} 2>/dev/null | awk -v marker="${mark}" 'p; $0 ~ marker {p=1}' | tail -n +3 | sort`
    b_result=`${mutation_binary_path} -csv < ${b_input}'/'${test_suite}'/'${file} 2>/dev/null | awk -v marker="${mark}" 'p; $0 ~ marker {p=1}' | tail -n +3 | sort`

    echo "a_result: ${a_result}"
    echo "b_result: ${b_result}"

    # Check whether two results comply with the oracle
    if [[ ${method} == "norec" ]]; then
        if test -z "${a_result}"; then # The number of a line, which is required for the norec oracle
            a_lines=0
        else
            a_lines=$(grep -c '^' <<< "${a_result}")
        fi
        if diff <(echo "${a_result}") <(echo "${b_result}") >/dev/null; then # a == b
            continue
        elif [[ ! "${b_result}" =~ ^[0-9]+$ ]]; then # b is an error message
            continue
        elif [ "${b_result}" -eq "${a_lines}" ]; then # len(a) == b
            continue
        else
            exit 1
        fi
    elif [[ ${method} == "aggregate" ]] && [[ ${a_result} =~ ${re_float} ]] && [[ ${b_result} =~ ${re_float} ]]; then
        diff=$(echo "scale=6; a = ${a_result}; b = ${b_result}; if (a > b) a - b else b - a" | bc)
        max=$(echo "scale=6; a = ${a_result#-}; b = ${b_result#-}; if (a > b) a else b" | bc) # absoulte values by '#-'
        thresh=$(echo "scale=6; 0.001 * $max + 0.001" | bc)
        if [ $(echo "$diff < $thresh" | bc) -eq 1 ]; then
            continue # Difference is less than the threshold, so it is not a bug
        else
            exit 1
        fi
    else 
        if diff <(echo "${a_result}") <(echo "${b_result}") >/dev/null; then # a == b
            continue
        else
            exit 1
        fi
    fi

done