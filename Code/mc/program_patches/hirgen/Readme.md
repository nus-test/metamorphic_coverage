# Configure HirGen
```bash
git clone https://github.com/haoyang9804/HirGen/
cd HirGen/
git checkout 322f22f
patch -p1 < /path/to/diff.patch
mkdir build
cd build
cmake ../
make -j100
mkdir log
```

# Run Hirgen to generate logs
```bash
for i in {1..3000}
do
   ./hirgen -num=20
   cp output.py log/${i}.py
done
```