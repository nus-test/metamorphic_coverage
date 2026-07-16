#!/bin/bash


# read configuration
source <(grep = configure.ini)

# allow called by other scripts, so checking whether there is a parameter
if [ ! -z $1 ]; then
    method=$1
fi

for folder in `ls ${cov_folder}/${program}/${method}/a`
do
    echo "Processing code coverage: ${program}/${method}/a/${folder}"
    gcovr -a "${cov_folder}/${program}/${method}/a/${folder}/*" -s --json-pretty -o ${cov_folder}/${program}/${method}/a/${folder}.json > /dev/null 2>&1
done

for folder in `ls ${cov_folder}/${program}/${method}/b`
do
    echo "Processing code coverage: ${program}/${method}/b/${folder}"
    gcovr -a "${cov_folder}/${program}/${method}/b/${folder}/*" -s --json-pretty -o ${cov_folder}/${program}/${method}/b/${folder}.json > /dev/null 2>&1
done

mkdir -p ${cov_folder}/${program}/${method}/cov

echo "Obtaining the sum of code coverage"
for file in `ls ${cov_folder}/${program}/${method}/a/`
do
    if [ -f ${cov_folder}/${program}/${method}/a/${file} ]
    then
        gcovr -a ${cov_folder}/${program}/${method}/a/${file} -a ${cov_folder}/${program}/${method}/b/${file} -s --json-pretty -o ${cov_folder}/${program}/${method}/cov/${file} > ${cov_folder}/${program}/${method}/cov/${file}.sum
        rm ${cov_folder}/${program}/${method}/a/${file}
        rm ${cov_folder}/${program}/${method}/b/${file}
    fi
done
echo "Done! Code coverage generated at ${cov_folder}/${program}/${method}/cov"
