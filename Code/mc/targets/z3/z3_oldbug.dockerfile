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

# build z3 (v4.8.13) for coverage
RUN cd /app && \
    git clone https://github.com/Z3Prover/z3.git z3 && \
    cd z3 && \
    git checkout 30e7c225cd510400eacd41d0a83e013b835a8ece && \
    CFLAGS="--coverage -fPIC -O0 -g" CPPFLAGS="--coverage -fPIC -O0 -g" CXXFLAGS="--coverage -fPIC -O0 -g" LDFLAGS="--coverage -fPIC -O0 -g" ./configure && \
    cd build && \
    make -j$(nproc)

COPY targets/z3/gcovr.cfg /app/z3/gcovr.cfg

WORKDIR /app/
