import os
import configparser

MARK = ''

def generate_test_case(common_content, file, mutated_content, output_folder, separator):
    with open(os.path.join(output_folder, file), 'a+') as output_file:
        # Write the extracted content to the output file
        output_file.writelines(common_content)
        output_file.write(separator)
        output_file.write(mutated_content)


def input_validation(input_path, output_path):
    if not os.path.isdir(input_path):
        print("Input file does not exist: " + input_path)
        exit(1)
    print("Detected " + str(len(os.listdir(log_folder))) + " log files in " + input_path)
    if os.path.isdir(output_path):
        print("Output folder already exists: " + output_path)
        exit(1)
    os.makedirs(output_a_folder)
    os.makedirs(output_b_folder)

def process_db_log_file(log_file):
    # Process the input log file
    current_num = 0
    last_is_b = True # The flag to check whether each pair of a and b is correct
    common_content = [] # The list for storing the DDL content
    query_id = 0
    with open(os.path.join(log_folder, log_file), 'r') as input_file:
        # Read lines one by one
        for line in input_file:
            # Check if the line starts with "SELECT"
            if line.startswith("a:"):
                if not last_is_b:
                    raise Exception("Double b entries detected: " + line)
                else:
                    last_is_b = False
                query_a = line[2:]
                # limit the number of test cases
                if (current_num >= process_number):
                    break
                current_num += 1
                generate_test_case(common_content, str(query_id)+".sql", query_a, os.path.join(output_a_folder, log_file), "SELECT '" + MARK + "';\n")
            elif line.startswith("b:"):
                if last_is_b:
                    raise Exception("Double a entries detected: " + line)
                else:
                    last_is_b = True
                query_b = line[2:]
                generate_test_case(common_content, str(query_id)+".sql", query_b, os.path.join(output_b_folder, log_file), "SELECT '" + MARK + "';\n")
                query_id += 1
            else:
                common_content.append(line)

    print(str(current_num) + " test cases have been processed in " + log_file)
    return current_num

def process_tvm_log_file(log_file):
    # Process the input log file
    with open(os.path.join(log_folder, log_file), 'r') as input_file:
        lines = input_file.readlines()
        graph_content = lines[0:lines.index("print('==original_start==')\n")]
        original_mod = lines[lines.index("print('==original_start==')\n")+1:lines.index("print('==original_end==')\n")]
        if method == "mutation":
            mutated_mod = lines[lines.index("print('==mutated_start==')\n")+1:lines.index("print('==mutated_end==')\n")]
        elif method == "optimization":
            mutated_mod = lines[lines.index("print('==optimized_start==')\n")+1:lines.index("print('==optimized_end==')\n")]
        else:
            raise Exception("Invalid method: " + method)
        generate_test_case(graph_content, log_file, ''.join(original_mod), os.path.join(output_a_folder, "1"), '\n')
        generate_test_case(graph_content, log_file, ''.join(mutated_mod), os.path.join(output_b_folder, "1"), '\n')


if __name__ == '__main__':
    config = configparser.ConfigParser()
    config.read('configure.ini')

    program = config['target']['program']
    method = config['target']['method']

    # HirGen includes the results of both oracles in a single log file
    if program == "tvm":
        log_folder = os.path.join(config['target']['log_folder'], program, "hirgen")
    else:
        log_folder = os.path.join(config['target']['log_folder'], program, method)

    output_folder = config['general']['testcase_folder']
    process_number = int(config['general']['process_number'])
    MARK = config['general']['mark']

    output_folder = os.path.join(output_folder, program, method)
    output_a_folder = os.path.join(output_folder, 'a/')
    output_b_folder = os.path.join(output_folder, 'b/')

    # Check whether the input and output folders are valid
    input_validation(log_folder, output_folder)

    # Process log files
    if program == "tvm": # TVM has an oracle pair in each log file
        os.mkdir(os.path.join(output_a_folder, "1"))
        os.mkdir(os.path.join(output_b_folder, "1"))
        current_num = 0
        for log_file in os.listdir(log_folder):
            process_tvm_log_file(log_file)        
            current_num += 1
            # limit the number of test cases
            if (current_num >= process_number):
                break
        print("Processed " + str(current_num) + " log files in " + log_folder)
    elif program == "sqlite" or program == "duckdb": # SQLancer has multiple oracle pairs in each log file
        for log_file in os.listdir(log_folder):
            os.mkdir(os.path.join(output_a_folder, log_file))
            os.mkdir(os.path.join(output_b_folder, log_file))
            if process_db_log_file(log_file) == 0:
                os.rmdir(os.path.join(output_a_folder, log_file))
                os.rmdir(os.path.join(output_b_folder, log_file))