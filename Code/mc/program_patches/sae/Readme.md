# Configure SAE
We do not need to patch SAE.
```bash
git clone https://github.com/ZJU-Automated-Reasoning-Group/smtfuzz/
cd smtfuzz
git checkout e270740
pip3 install z3-solver
cp ../yinyang/sat_benchmark/*/sat/* seed # reuse the same test cases for Yinyang
```

# Run SAE to generate test cases
```bash
mkdir -p sae/a/log/
mkdir -p sae/b/log/
count=0
for file in `ls seed`
do
    cp seed/${file} sae/a/log/${count}.smt2
    python3 ./smtfuzz/examples/mutation.py --input seed/${file} --output sae/b/log/${count}.smt2
    count=$((count+1))
done
```