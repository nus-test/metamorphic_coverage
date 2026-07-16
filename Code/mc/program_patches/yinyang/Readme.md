
# Download Yinyang
```bash
git clone https://github.com/testsmt/yinyang
cd yinyang
git checkout f38bb10
patch -p1 < /path/to/diff.patch
```


# Preprocess the benchmarks (FP: floating point is not supported by CVC4, and BV: bit vector incurs crash in Yinyang, so we remove both)
```bash
git clone https://github.com/testsmt/semantic-fusion-seeds sat_benchmark
rm -rf sat_benchmark/FP/
rm -rf sat_benchmark/BV/
rm -rf sat_benchmark/QF_ABV
rm -rf sat_benchmark/QF_BV
rm -rf sat_benchmark/QF_FP
rm -rf sat_benchmark/QF_BVFP
rm -rf sat_benchmark/AUFBVDTLIA
rm -rf sat_benchmark/QF_ABVFP
cp -r sat_benchmark unsat_benchmark
rm -rf sat_benchmark/*/unsat    
rm -rf unsat_benchmark/*/sat
```

# Run Yinyang on the benchmarks to generate test cases
```bash
rm -rf out
mkdir -p out/a/log/
mkdir -p out/b/log/
./bin/yinyang "z3 model_validate=true" -L 3000 -o sat -s fusion ./sat_benchmark
mv out out_sat
mkdir -p out/a/log/
mkdir -p out/b/log/
./bin/yinyang "z3 model_validate=true" -L 3000 -o unsat -s fusion ./unsat_benchmark
mv out out_unsat
```
Or using cvc4 to generate test cases. Since Yinyang is not specific to SMT solvers, so both Z3 and CVC4 can be used.
```bash
./bin/yinyang "./cvc4 --check-models --incremental --strings-exp --produce-models -q" -L 3000 -o sat -s fusion ./sat_benchmark
```

Since some formulas take too long time to solve, so we limit the file size to 3000 bytes: `-L 3000`.

CTRL+C to stop the execution of Yinyang, and the generated test cases are in the `out` folder.

The generated test cases can be directly copied into the `sql` folder, instead of the `log` folder.
