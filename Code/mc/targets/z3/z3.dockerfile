FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN rm -rf /var/lib/apt/lists/*
RUN apt-get clean

# Update Ubuntu Software repository
RUN apt-get update
RUN apt-get install -y git wget vim python3 python3-pip cmake clang-15 llvm-15 curl crudini python-is-python3
RUN pip3 install gcovr==6.0 iniparse

RUN mkdir /app
COPY targets/z3/mull.yml /app/mull.yml
COPY targets/z3/configure.ini /app/configure.ini

# build z3 (v4.13.0) for coverage
RUN cd /app && \
    git clone https://github.com/Z3Prover/z3.git z3 && \
    cd z3 && \
    git checkout 3049f57 && \
    CFLAGS="--coverage -fPIC -O0 -g" CPPFLAGS="--coverage -fPIC -O0 -g" CXXFLAGS="--coverage -fPIC -O0 -g" LDFLAGS="--coverage -fPIC -O0 -g" ./configure && \
    cd build && \
    make -j$(nproc)

COPY targets/z3/gcovr.cfg /app/z3/gcovr.cfg

RUN curl -1sLf 'https://dl.cloudsmith.io/public/mull-project/mull-stable/setup.deb.sh' | bash && \
    apt-get update && \
    apt-get install mull-15
    
ENV MULL_CONFIG=/app/mull.yml

# build z3 for mutation testing
RUN cd /app && \
    git clone https://github.com/Z3Prover/z3.git z3_mull && \
    cd z3_mull && \
    git checkout 3049f57 && \
    CC=clang-15 CXX=clang++-15 CFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g" CXXFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g" ./configure && \
    cd build && \
    make -j$(nproc)

RUN update-alternatives --install /usr/bin/mull-runner mull-runner /usr/bin/mull-runner-15 1

WORKDIR /app/
ENTRYPOINT [ "./scripts/main.sh" ]
CMD ["/bin/bash"]