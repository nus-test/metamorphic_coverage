import json
import os
import sys
import configparser

# Experimental configuration
# 0: measure the branch is covered or not without considering hit counts
# 1: measure the difference of the hit counts of coverage
metric_method = 0


def input_validation(input_folder, a_folder, b_folder, diff_folder):
    if not os.path.isdir(input_folder):
        print("Input folder does not exist: " + input_folder)
        exit(1)
    if not os.path.isdir(a_folder):
        print("Input folder does not exist: " + a_folder)
        exit(1)
    if not os.path.isdir(b_folder):
        print("Input folder does not exist: " + b_folder)
        exit(1)
    if os.path.isdir(diff_folder):
        print("Output folder already exists: " + diff_folder)
        exit(1)
    os.makedirs(diff_folder)

def diff_cov(a_folder, b_folder, id):
    # read two json files and evaluate the difference
    with open(os.path.join(a_folder, id)) as f1:
        first_file = json.load(f1)
    with open(os.path.join(b_folder, id)) as f2:
        second_file = json.load(f2)

    for file_i in range(len(first_file['files'])):
        # measure the function coverage difference
        for line_i in range(len(first_file['files'][file_i]['functions'])):
            if first_file['files'][file_i]['functions'][line_i]['lineno'] != second_file['files'][file_i]['functions'][line_i]['lineno']:
                raise Exception("Function number does not match!")
            if metric_method:
                first_file['files'][file_i]['functions'][line_i]['execution_count'] = abs(first_file['files'][file_i]['functions'][line_i]['execution_count'] - second_file['files'][file_i]['functions'][line_i]['execution_count'])
            else:
                if first_file['files'][file_i]['functions'][line_i]['execution_count'] != 0 and second_file['files'][file_i]['functions'][line_i]['execution_count'] != 0:
                    first_file['files'][file_i]['functions'][line_i]['execution_count'] = 0
                elif first_file['files'][file_i]['functions'][line_i]['execution_count'] == 0 and second_file['files'][file_i]['functions'][line_i]['execution_count'] == 0:
                    first_file['files'][file_i]['functions'][line_i]['execution_count'] = 0
                else:
                    first_file['files'][file_i]['functions'][line_i]['execution_count'] = 1

        # measure the line coverage difference
        for line_i in range(len(first_file['files'][file_i]['lines'])):
            if first_file['files'][file_i]['lines'][line_i]['line_number'] != second_file['files'][file_i]['lines'][line_i]['line_number']:
                raise Exception("Line number does not match!")
            if metric_method:
                first_file['files'][file_i]['lines'][line_i]['count'] = abs(first_file['files'][file_i]['lines'][line_i]['count'] - second_file['files'][file_i]['lines'][line_i]['count'])
            else:
                if first_file['files'][file_i]['lines'][line_i]['count'] != 0 and second_file['files'][file_i]['lines'][line_i]['count'] != 0:
                    first_file['files'][file_i]['lines'][line_i]['count'] = 0
                elif first_file['files'][file_i]['lines'][line_i]['count'] == 0 and second_file['files'][file_i]['lines'][line_i]['count'] == 0:
                    first_file['files'][file_i]['lines'][line_i]['count'] = 0
                else:
                    first_file['files'][file_i]['lines'][line_i]['count'] = 1
            for fun_i in range(len(first_file['files'][file_i]['lines'][line_i]['branches'])):
                if metric_method:
                    first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] = abs(first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] - second_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'])
                else:
                    if first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] != 0 and second_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] != 0:
                        first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] = 0
                    elif first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] == 0 and second_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] == 0:
                        first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] = 0
                    else:
                        first_file['files'][file_i]['lines'][line_i]['branches'][fun_i]['count'] = 1

    with open(os.path.join(diff_folder, id), 'w') as f3:
        json.dump(first_file, f3, indent=4)


if __name__ == '__main__':
    config = configparser.ConfigParser()
    config.read('configure.ini')

    # allow called by other scripts, so checking whether there is a parameter
    if len(sys.argv) > 1:
        config['target']['method'] = sys.argv[1]

    input_folder = os.path.join(config['general']['cov_folder'], config['target']['program'], config['target']['method'])    
    a_folder = os.path.join(input_folder, 'a/')
    b_folder = os.path.join(input_folder, 'b/')
    diff_folder = os.path.join(input_folder, 'diff/')
    binary_folder = config['target']['binary_folder']


    input_validation(input_folder, a_folder, b_folder, diff_folder)

    # traverse folder
    for _, dirs, _ in os.walk(a_folder):
        for dir in dirs:
            os.makedirs(os.path.join(diff_folder, dir))
            for _, _, files in os.walk(os.path.join(a_folder, dir)):
                for file in files:
                    print("Processing differential coverage: " + os.path.join(dir, file))
                    diff_cov(a_folder, b_folder, os.path.join(dir, file))

    # Execute gcov to obtain the sum of coverage
    print("Obtaining the sum of differential coverage")
    for _, dirs, _ in os.walk(diff_folder):
        for dir in dirs:
            string = "gcovr -a '" + os.path.join(diff_folder, dir) + "/*' --json-pretty -s -o " + os.path.join(diff_folder, dir + ".json") + "> " + os.path.join(diff_folder, dir + ".sum")
            os.system(string)
    print("Done! Differential coverage generated at " + diff_folder + " folder.")
