#!/bin/bash

# update the configuration file from environment variables if they exist
if [ ! -z ${method} ]; then
    crudini --set configure.ini target method ${method}
    echo "===Updated method to ${method}==="
fi
if [ ! -z ${log_folder} ]; then
    crudini --set configure.ini target log_folder ${log_folder}
    echo "===Updated log folder to ${log_folder}==="
fi
if [ ! -z ${process_number} ]; then
    crudini --set configure.ini general process_number ${process_number}
    echo "===Updated process number to ${process_number}==="
fi

# read configuration
source <(grep = configure.ini)

# Preprocess steps
# 1. convert raw logs to metamorphic relations
# 2. sample test cases
if [ ! -z ${preprocess} ]; then
    echo "Running preprocessing steps......"
    python3 scripts/log2testcase.py && \
    python3 scripts/sampling_testcase.py
fi


# 2. run gcov to get raw coverage for each test case
if [ ! -z ${raw_cov} ]; then
    echo "Running raw coverage measurement......"
    start_time=`date +%s`
    ./scripts/testcase2cov.sh
    end_time=`date +%s`
    echo "Time (second) elapsed for measuring raw coverage: $((end_time-start_time))s"
    echo "Time (second) elapsed for measuring raw coverage: $((end_time-start_time))s" > ${cov_folder}/${program}/${method}/raw_cov_time.txt
fi

# Measuring line coverage
if [ ! -z ${sum_cov} ]; then
    echo "Running line coverage measurement......"
    start_time=`date +%s`
    ./scripts/coverage_code.sh
    end_time=`date +%s`
    echo "Time (second) elapsed for measuring line coverage: $((end_time-start_time))s"
    echo "Time (second) elapsed for measuring line coverage: $((end_time-start_time))s" > ${cov_folder}/${program}/${method}/cov/sum_cov_time.txt
fi

# Measuring differential coverage
if [ ! -z ${diff_cov} ]; then
    echo "Running differential coverage measurement......"
    start_time=`date +%s`
    python3 scripts/coverage_metamorphic.py
    end_time=`date +%s`
    echo "Time (second) elapsed for measuring differential coverage: $((end_time-start_time))s"
    echo "Time (second) elapsed for measuring differential coverage: $((end_time-start_time))s" > ${cov_folder}/${program}/${method}/diff/diff_cov_time.txt
fi

# Measuring mutation score
if [ ! -z ${mutation} ]; then
    echo "Running mutation testing......"
    if [[ ${program} == "tvm" ]]; then
        export TVM_HOME=/app/tvm_mull
        export PYTHONPATH=${TVM_HOME}/python
    fi
    start_time=`date +%s`
    ./scripts/mull.sh
    end_time=`date +%s`
    echo "Time (second) elapsed for mutation testing: $((end_time-start_time))s"
    echo "Time (second) elapsed for mutation testing: $((end_time-start_time))s" > ${cov_folder}/${program}/${method}/mutation/mutation_time.txt
fi