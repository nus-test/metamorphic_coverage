FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN apt update && apt install -y git build-essential python3 python3-setuptools python3-dev python3-pip tclsh crudini curl vim clang llvm libtinfo-dev zlib1g-dev libedit-dev libxml2-dev cmake wget
RUN pip3 install gcovr==6.0 iniparse numpy decorator attrs scipy

RUN mkdir /app
COPY targets/tvm/mull.yml /app/mull.yml
COPY targets/tvm/configure.ini /app/configure.ini

RUN cd /app && \
    git clone --recursive https://github.com/apache/tvm tvm && \
    cd tvm && \
    git checkout 124813f && \
    git submodule init && \
    git submodule update && \
    mkdir build && \
    cp cmake/config.cmake build/ && \
    cd build && \
    sed -i 's/set(USE_LLVM OFF)/set(USE_LLVM ON)/g' config.cmake && \
    cmake ../ -DCMAKE_C_FLAGS="--coverage -fPIC -O0 -g" -DCMAKE_CXX_FLAGS="--coverage -fPIC -O0 -g" -DCMAKE_EXE_LINKER_FLAGS_INIT="--coverage -fPIC -O0 -g" -DCMAKE_SHARED_LINKER_FLAGS_INIT="--coverage -fPIC -O0 -g" -DCMAKE_MODULE_LINKER_FLAGS_INIT="--coverage -fPIC -O0 -g" && \
    make -j$(nproc)
ENV TVM_HOME=/app/tvm
ENV PYTHONPATH=$TVM_HOME/python

COPY targets/tvm/gcovr.cfg /app/tvm/gcovr.cfg

# Configure mull framework
RUN curl -1sLf 'https://dl.cloudsmith.io/public/mull-project/mull-stable/setup.deb.sh' | bash && \
    apt-get update && \
    apt-get install mull-14

ENV MULL_CONFIG=/app/mull.yml


RUN cd /app && \
    git clone --recursive https://github.com/apache/tvm tvm_mull && \
    cd tvm_mull && \
    git checkout 124813f && \
    git submodule init && \
    git submodule update && \
    mkdir build && \
    cp cmake/config.cmake build/ && \
    cd build && \
    sed -i 's/set(USE_LLVM OFF)/set(USE_LLVM ON)/g' config.cmake && \
    cmake ../ -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_C_FLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-14 -g -grecord-command-line" -DCMAKE_CXX_FLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-14 -g -grecord-command-line" && \
    make -j$(nproc)

# Unify mull versions
RUN update-alternatives --install /usr/bin/mull-runner mull-runner /usr/bin/mull-runner-14 1

WORKDIR /app/
ENTRYPOINT [ "./scripts/main.sh" ]
CMD ["/bin/bash"]