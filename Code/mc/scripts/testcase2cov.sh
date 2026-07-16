#!/bin/bash

# read configuration
source <(grep = configure.ini)


# The folder with _temp suffix includes the sampled test cases
if [ -d ${testcase_folder}/${program}/sampled_${method} ]; then
    echo "Using sampled test cases"
    input="${testcase_folder}/${program}/sampled_${method}"
elif [ -d ${testcase_folder}/${program}/${method} ]; then
    input="${testcase_folder}/${program}/${method}"
else
    echo "Test case folder does not exist: "${testcase_folder}/${program}/${method}
    exit 1
fi

output="${cov_folder}/${program}/${method}"
# check if output file exists
if [ -d ${output}/a ]; then
    echo "Coverage folder already exists: "${output}/a
    exit 1
fi

# create output folder
mkdir -p ${output}/a
mkdir -p ${output}/b

# clear the coverage
gcovr -r ${binary_folder} -s -d > /dev/null 2>&1


# traverse the each subfolder in the folder and run each test case
for folder in `ls ${input}/a/`
do
    mkdir -p ${output}/a/${folder}
    for file in `ls ${input}/a/${folder}/`
    do
        echo "Processing gcovr for test case a: ${folder} ${file}"
        if [ ${program} == "z3" ]; then
            timeout 5s ${binary_path} model_validate=true ${input}/a/${folder}/${file} > /dev/null 2>&1
        elif [ ${program} == "cvc4" ]; then
            timeout 5s ${binary_path} --check-models --incremental --strings-exp --produce-models -q ${input}/a/${folder}/${file} > /dev/null 2>&1
        else
            ${binary_path} < ${input}/a/${folder}/${file} > /dev/null 2>&1
        fi
        gcovr --gcov-ignore-parse-errors=negative_hits.warn_once_per_file -r ${binary_folder} -s --json-pretty -o ${output}/a/${folder}/${file}.json -d > /dev/null 2>&1
    done
done

for folder in `ls ${input}/b/`
do
    mkdir -p ${output}/b/${folder}
    for file in `ls ${input}/b/${folder}/`
    do
        echo "Processing gcovr for test case b: ${folder} ${file}"
        if [ ${program} == "z3" ]; then
            timeout 5s ${binary_path} model_validate=true ${input}/b/${folder}/${file} > /dev/null 2>&1
        elif [ ${program} == "cvc4" ]; then
            timeout 5s ${binary_path} --check-models --incremental --strings-exp --produce-models -q ${input}/b/${folder}/${file} > /dev/null 2>&1
        else
            ${binary_path} < ${input}/b/${folder}/${file} > /dev/null 2>&1
        fi
        gcovr --gcov-ignore-parse-errors=negative_hits.warn_once_per_file -r ${binary_folder} -s --json-pretty -o ${output}/b/${folder}/${file}.json -d > /dev/null 2>&1
    done
done

echo "Done!"