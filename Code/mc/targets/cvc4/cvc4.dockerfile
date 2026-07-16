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
COPY targets/cvc4/cvc4.patch /app/cvc4.patch

# build cvc4 for coverage
RUN cd /app && \
    git clone https://github.com/CVC4/CVC4-archived.git cvc4 && \
    cd cvc4 && \
    git checkout 40eac7f && \
    ./contrib/get-antlr-3.4 && \
    ./configure.sh debug --coverage && \
    patch -p1 --input=/app/cvc4.patch && \
    cd build && \
    make -j$(nproc)


RUN curl -1sLf 'https://dl.cloudsmith.io/public/mull-project/mull-stable/setup.deb.sh' | bash && \
    apt-get update && \
    apt-get install mull-15
    
ENV MULL_CONFIG=/app/mull.yml

# build cvc4 for mutation testing
RUN cd /app && \
    git clone https://github.com/CVC4/CVC4-archived.git cvc4_mull && \
    cd cvc4_mull && \
    git checkout 40eac7f && \
    ./contrib/get-antlr-3.4 && \
    CC=clang-15 CXX=clang++-15 CFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g -grecord-command-line" CXXFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g -grecord-command-line" ./configure.sh debug && \
    cd build && \
    make -j$(nproc)

RUN update-alternatives --install /usr/bin/mull-runner mull-runner /usr/bin/mull-runner-15 1

WORKDIR /app/
ENTRYPOINT [ "./scripts/main.sh" ]
CMD ["/bin/bash"]