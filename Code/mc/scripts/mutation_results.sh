#!/bin/bash

# read arguments
if [ $# -ne 1 ]; then
    echo "Usage: $0 <target_path>"
    exit 1
fi
target_path=$1


# traverse target folder with the suffix of .sqlite
for db_file in `ls ${target_path}/*.sqlite`
do
    count=`sqlite3 ${db_file} 'select count(*) from mutant where status=1;'`
    echo ${db_file}": "${count}
done