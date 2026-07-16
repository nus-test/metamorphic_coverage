#!/bin/bash

source <(grep = configure.ini)

folder=file.log

# Set the path for better readability
base_path_a="${cov_folder}/${program}/${method}/a/${folder}"
base_path_b="${cov_folder}/${program}/${method}/b/${folder}"
base_path_diff="${cov_folder}/${program}/${method}/diff/${folder}"

# Count total number of files in the directory
total_files=$(find "$base_path_a" -type f | wc -l)

if [ "$total_files" -eq 0 ]; then
  echo "No files found in $base_path_a"
  exit 1
fi

echo "num, cov, diff"
for range in $(seq 1 300); do
    # Get a random number between 1 and the total number of files
    num_files=$(shuf -i 1-"$total_files" -n 1)

    # Find all files in the directory and randomly select the determined number
    selected_files=$(find "$base_path_a" -type f | shuf -n "$num_files")

    # Build the gcovr command with selected files from both a and b folders
    cov_cmd="gcovr"
    diff_cmd="gcovr"
    for file_a in $selected_files; do
    # Get just the filename without path
    filename=$(basename "$file_a")
    # Construct the corresponding path in folder b
    file_b="$base_path_b/$filename"
    file_diff="$base_path_diff/$filename"
    
    # Add file from folder a
    cov_cmd+=" -a \"$file_a\""
    
    # Check if corresponding file exists in folder b, and add it
    if [ -f "$file_b" ]; then
        cov_cmd+=" -a \"$file_b\""
    fi

    diff_cmd+=" -a \"$file_diff\""
    done
    cov_cmd+=" -s"
    diff_cmd+=" -s"

    # Execute the command
    #echo "Number of files selected: $num_files"
    #echo "Coverage: ${cov_cmd}"
    coverage_percent=$(eval $cov_cmd | grep "lines" | sed -E 's/.*lines: ([0-9.]+)%.*/\1/')
    diff_percent=$(eval $diff_cmd | grep "lines" | sed -E 's/.*lines: ([0-9.]+)%.*/\1/')
    echo "$num_files, $coverage_percent, $diff_percent"

done


