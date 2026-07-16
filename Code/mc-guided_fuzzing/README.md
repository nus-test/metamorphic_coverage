# MC-guided Fuzzing
This folder includes the code for Q4. MC-guided Fuzzing.


## Requirements
The code is based on SQLancer, so it has the same requirements as SQLancer.
* Java 11 or above
* [Maven](https://maven.apache.org/) (`sudo apt install maven` on Ubuntu)

Additionally, we require compiler clang for building JNI code for collecting coverage information.

## Building
1. Build the JNI code for collecting coverage information.
```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
cd src/sqlancer/
clang -shared -fPIC -I${JAVA_HOME}/include -I${JAVA_HOME}/include/linux SharedMemory.c -o libsharedmemory.so
sudo mv libsharedmemory.so /usr/lib/jni/
```

2. Copy the instrumented jar files to system folder.
We instrumented SQLite and DuckDB by AFLPlusPlus. The instrumented jar files are in `instrumented-jars/` folder. We need to copy them to the system folder. 
```bash
cp instrumented-jars/sqlite-jdbc-3.39.2.1.jar ~/.m2/repository/org/xerial/sqlite-jdbc/3.39.2.1/sqlite-jdbc-3.39.2.1.jar
cp instrumented-jars/duckdb_jdbc-0.5.1.jar ~/.m2/repository/org/duckdb/duckdb_jdbc/0.5.1/duckdb_jdbc-0.5.1.jar
```

3. Build the SQLancer tool.
```bash
mvn package -DskipTests
cd target
```

4. Run SQLite
```bash
ipcmk -M 65536  
```
It returns a key, which is used for the following command.
```bash
__AFL_SHM_ID=key timeout 24h java -jar ../../../sqlancer-2.0.0.jar --num-threads 1 --ccg-enable true sqlite3 --oracle WHERE
```
`--ccg-enable true` enables the code coverage guiadance, `--mcg-enable true` enables the metamorphic coverage guidance, `--qpg-enable true` enables the query plan guidance. Note that the three options are exclusive, and only one can be enabled at a time.

`--oracle WHERE` specifies the metamorphic relation including AGGREGATE, DISTINCT, GROUPBY, HAVING, WHERE, NOREC. 

The tool will print the progress information every five seconds, and we can see the number of bugs in the progress information.

5. Run DuckDB
```bash
ipcmk -M 975715
```
It returns a key, which is used for the following command.
```bash
__AFL_SHM_ID=key AFL_MAP_SIZE=975715 timeout 24h java -jar ../../../sqlancer-2.0.0.jar --num-threads 1 --ccg-enable true duckdb --oracle WHERE
```

The paramters are the same as SQLite.


# Code Reference
* The coverage collection part is implemented via Java Native Interface (JNI) technique in the file `src/sqlancer/SharedMemory.c`.
* The core logic for metamorphic coverage guidance is implemented in the function `generateAndTestDatabaseWithMetamorphicCoverageGuidance()` at the file `src/sqlancer/sqlite3/ProviderAdapter.java`. 
* The core logic for code coverage guidance is implemented in the function `generateAndTestDatabaseWithCodeCoverageGuidance()` at the file `src/sqlancer/sqlite3/ProviderAdapter.java`. 