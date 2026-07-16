FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN apt update && apt install -y git build-essential crudini python3 python3-pip wget curl unzip vim clang-15 llvm-15 cmake ninja-build bc
RUN pip3 install gcovr==6.0 iniparse

RUN mkdir /app
COPY targets/duckdb/mull.yml /app/mull.yml
COPY targets/duckdb/configure.ini /app/configure.ini

RUN cd /app && \
    wget https://github.com/duckdb/duckdb/archive/refs/tags/v0.5.1.zip && \
    unzip v0.5.1.zip && \
    mv duckdb-0.5.1 duckdb && \
    cd duckdb && \
    GEN=ninja make CFLAGS="--coverage -fPIC -O0 -g" CPPFLAGS="--coverage -fPIC -O0 -g" CXXFLAGS="--coverage -fPIC -O0 -g" LDFLAGS="--coverage -fPIC -O0 -g"

COPY targets/duckdb/gcovr.cfg /app/duckdb/gcovr.cfg

# Configure mull framework
RUN curl -1sLf 'https://dl.cloudsmith.io/public/mull-project/mull-stable/setup.deb.sh' | bash && \
    apt-get update && \
    apt-get install mull-15

ENV MULL_CONFIG=/app/mull.yml


RUN cd /app && \
    unzip v0.5.1.zip && \
    mv duckdb-0.5.1 duckdb_mull && \
    cd duckdb_mull && \
    GEN=ninja make CC=clang-15 CXX=clang++-15 CFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g -grecord-command-line" CXXFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g -grecord-command-line"

RUN update-alternatives --install /usr/bin/mull-runner mull-runner /usr/bin/mull-runner-15 1

WORKDIR /app/
ENTRYPOINT [ "./scripts/main.sh" ]
CMD ["/bin/bash"]