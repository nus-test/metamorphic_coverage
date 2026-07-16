#!/usr/bin/env bash

# read configuration
source <(grep = configure.ini)


# The folder with sampled_ prefix includes the sampled test cases
if [ -d ${testcase_folder}/${program}/sampled_${method} ]; then
    echo "Using sampled test cases"
    input="${testcase_folder}/${program}/sampled_${method}"
elif [ -d ${testcase_folder}/${program}/${method} ]; then
    input="${testcase_folder}/${program}/${method}"
else
    echo "Test case folder does not exist: "${testcase_folder}/${program}/${method}
    exit 1
fi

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

# check if output folder exists
if [ -d ${cov_folder}/${program}/${method}/mutation ]; then
    echo "${cov_folder}/${program}/${method}/mutation already exists!"
    exit 1
fi
mkdir -p ${cov_folder}/${program}/${method}/mutation

# traverse the folder and run each test suite
for test_suite in `ls ${a_input}`
do  
    echo "Evaluating mutation score for the test suite: ${test_suite}"
    mull-runner ${mutation_binary_path} --test-program=scripts/mull_harness_${program}.sh ${input} ${test_suite} --workers 50 --reporters SQLite --ide-reporter-show-killed --report-dir ${cov_folder}/${program}/${method}/mutation --report-name mull_${test_suite} > ${cov_folder}/${program}/${method}/mutation/mull_${test_suite}.sum
    if [[ ${program} == "tvm" ]]; then
        pkill -f python3
    else
        pkill -f ${mutation_binary_path}
    fi
done
