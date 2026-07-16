# Configure SQLancer
```bash
git clone https://github.com/sqlancer/sqlancer
cd sqlancer
git checkout e3fbde0d
patch -p1 < /path/to/diff.patch
mvn -B package -DskipTests=true
cd target
```

# Run SQLancer to generate logs

```bash
java -jar sqlancer-2.0.0.jar --num-tries 1 --log-each-select true --num-threads 1 --max-generated-databases 1 --num-queries 100000 sqlite3 --oracle ALL
java -jar sqlancer-2.0.0.jar --num-tries 1 --log-each-select true --num-threads 1 --max-generated-databases 1 --num-queries 100000 duckdb --oracle ALL
cd logs
grep "; -- " sqlite3/database0-cur.log > sqlite_ddl.log
grep "^norec" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_norec.log
cat sqlite_ddl.log sqlite_norec.log > /path/to/logs/sqlite/norec/sqlite_norec.log
grep "^where" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_where.log
cat sqlite_ddl.log sqlite_where.log > /path/to/logs/sqlite/norec/sqlite_where.log
grep "^aggregate" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_aggregate.log
cat sqlite_ddl.log sqlite_aggregate.log > /path/to/logs/sqlite/norec/sqlite_aggregate.log
grep "^groupby" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_groupby.log
cat sqlite_ddl.log sqlite_groupby.log > /path/to/logs/sqlite/norec/sqlite_groupby.log
grep "^having" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_having.log
cat sqlite_ddl.log sqlite_having.log > /path/to/logs/sqlite/norec/sqlite_having.log
grep "^distinct" sqlite3/database0-cur.log|cut -d "|" -f 2- > sqlite_distinct.log
cat sqlite_ddl.log sqlite_distinct.log > /path/to/logs/sqlite/norec/sqlite_distinct.log

grep "; -- " duckdb/database0-cur.log > duckdb_ddl.log
grep "^norec" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_norec.log
cat duckdb_ddl.log duckdb_norec.log > /path/to/logs/duckdb/norec/duckdb_norec.log
grep "^where" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_where.log
cat duckdb_ddl.log duckdb_where.log > /path/to/logs/duckdb/norec/duckdb_where.log
grep "^aggregate" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_aggregate.log
cat duckdb_ddl.log duckdb_aggregate.log > /path/to/logs/duckdb/norec/duckdb_aggregate.log
grep "^groupby" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_groupby.log
cat duckdb_ddl.log duckdb_groupby.log > /path/to/logs/duckdb/norec/duckdb_groupby.log
grep "^having" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_having.log
cat duckdb_ddl.log duckdb_having.log > /path/to/logs/duckdb/norec/duckdb_having.log
grep "^distinct" duckdb/database0-cur.log|cut -d "|" -f 2- > duckdb_distinct.log
cat duckdb_ddl.log duckdb_distinct.log > /path/to/logs/duckdb/norec/duckdb_distinct.log
```