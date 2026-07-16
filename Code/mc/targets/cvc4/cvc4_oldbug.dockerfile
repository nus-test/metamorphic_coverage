FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN rm -rf /var/lib/apt/lists/*
RUN apt-get clean

# Update Ubuntu Software repository
RUN apt-get update
RUN apt-get install -y git wget vim crudini python3 python3-pip cmake libgmp3-dev openjdk-17-jdk clang-15 llvm-15 curl python-is-python3 cxxtest
RUN pip3 install gcovr==6.0 iniparse antlr4-python3-runtime==4.9.2 ffg toml

RUN mkdir /app
COPY targets/cvc4/mull.yml /app/mull.yml
COPY targets/cvc4/configure.ini /app/configure.ini

# build cvc4 for coverage
RUN cd /app && \
    git clone https://github.com/CVC4/CVC4-archived.git cvc4 && \
    cd cvc4 && \
    git checkout 16c2fe5ec2ebb29da131aa590a4a0b79b1e94dc9 && \
    ./contrib/get-antlr-3.4 && \
    ./configure.sh debug --coverage && \
    cd build && \
    make -j$(nproc)
    
WORKDIR /app/