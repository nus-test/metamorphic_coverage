""" 
This script is a standalone script for randomly sampling a fixed number of test cases from the test case (default sql) folder.
The sampled test suites will be stored in the temp folder.
"""

import io
import os
import shutil
import random
import configparser


# Experimental configuration
# 0: sampling without considering the bug-inducing test cases in the bug folder
# 1: sampling with considering the bug-inducing test cases in the bug folder
include_bug = 0

def sampling(cov_path, bug_path, sample_number):
    cov_path_a = os.path.join(cov_path, 'a/')
    bug_cov_path_a = os.path.join(bug_path, 'a/')
    cov_files = []
    for root, _, files in os.walk(cov_path_a):
        for file in files:
            cov_files.append(os.path.relpath(os.path.join(root, file), cov_path_a))

    bug_cov_files = []
    for root, _, files in os.walk(bug_cov_path_a):
        for file in files:
            bug_cov_files.append(os.path.relpath(os.path.join(root, file), bug_cov_path_a))

    if include_bug:
        selected_bug_cov_files = random.sample(bug_cov_files, random.randint(0, bug_cov_files.__len__()))
    else:
        selected_bug_cov_files = []
    selected_cov_files = random.sample(cov_files, sample_number - selected_bug_cov_files.__len__())
    return selected_cov_files, selected_bug_cov_files


if __name__ == '__main__':
    config = configparser.ConfigParser()
    config.read('configure.ini')

    program = config['target']['program']
    method = config['target']['method']
    cov_folder = config['general']['testcase_folder']
    sample_number = int(config['general']['sample_number'])

    bug_path = os.path.join(cov_folder, program, 'bugs')
    cov_path = os.path.join(cov_folder, program, method)

    # Check the temporary folder for the analysis
    sampled_folder = 'sampled_'+method
    sample_path = os.path.join(cov_folder, program, sampled_folder)
    sample_path_a = os.path.join(sample_path, 'a')
    sample_path_b = os.path.join(sample_path, 'b')
    if os.path.isdir(sample_path):
        print("Temporary folder already exists: " + sample_path)
        exit(1)
    os.makedirs(sample_path_a)
    os.makedirs(sample_path_b)

    for i in range(1, 11):
        print("Sampling " + str(i) + "...")
        selected_cov_files, selected_bug_cov_files = sampling(cov_path, bug_path, sample_number)

        sample_path_a_i = os.path.join(sample_path_a, str(i))
        sample_path_b_i = os.path.join(sample_path_b, str(i))
        os.makedirs(sample_path_a_i)
        os.makedirs(sample_path_b_i)

        for file in selected_cov_files:
            shutil.copy(os.path.join(cov_path, 'a', file), os.path.join(sample_path_a_i, file.replace('/', '_')))
            shutil.copy(os.path.join(cov_path, 'b', file), os.path.join(sample_path_b_i, file.replace('/', '_')))
        for file in selected_bug_cov_files:
            shutil.copy(os.path.join(bug_path, 'a', file), os.path.join(sample_path_a_i, 'bug_' + file.replace('/', '_')))
            shutil.copy(os.path.join(bug_path, 'b', file), os.path.join(sample_path_b_i, 'bug_' + file.replace('/', '_')))
        with io.open(os.path.join(sample_path, 'bug_number.txt'), 'a+') as f:
            f.write(str(i) + ") bug number: " + str(selected_bug_cov_files.__len__()))
            f.write("\n")