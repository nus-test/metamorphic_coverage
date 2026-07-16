FROM ubuntu:18.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN apt update && apt install -y git build-essential python3.8 python3-pip wget curl unzip vim cmake ninja-build libxslt1-dev libxml2
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.8 1
RUN pip3 install --upgrade pip && \
    pip3 install markupsafe gcovr==6.0 iniparse

RUN mkdir /app
COPY targets/duckdb/mull.yml /app/mull.yml
COPY targets/duckdb/configure.ini /app/configure.ini

RUN cd /app && \
    git clone https://github.com/duckdb/duckdb.git duckdb && \
    cd duckdb && \
    # git checkout a09d2f4 && \
    git checkout bc9f086 && \
    GEN=ninja make CFLAGS="--coverage -fPIC -O0 -g" CPPFLAGS="--coverage -fPIC -O0 -g" CXXFLAGS="--coverage -fPIC -O0 -g" LDFLAGS="--coverage -fPIC -O0 -g"

COPY targets/duckdb/gcovr.cfg /app/duckdb/gcovr.cfg

WORKDIR /app/