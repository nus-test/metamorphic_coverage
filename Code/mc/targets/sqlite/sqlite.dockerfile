FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Africa/Lusaka

RUN apt update && apt install -y git build-essential python3 python3-pip tclsh crudini curl vim clang-15 llvm-15
RUN pip3 install gcovr==6.0 iniparse

RUN mkdir /app
COPY targets/sqlite/mull.yml /app/mull.yml
COPY targets/sqlite/configure.ini /app/configure.ini

RUN cd /app && \
    git clone https://github.com/sqlite/sqlite sqlite && \
    cd sqlite && \
    git checkout 0450236c6cb12447678f1f0442934aceae0d7421 && \
   ./configure --enable-all && \
    make CFLAGS="--coverage -fPIC -O0 -g" CPPFLAGS="--coverage -fPIC -O0 -g" CXXFLAGS="--coverage -fPIC -O0 -g" LDFLAGS="--coverage -fPIC -O0 -g"

# Configure mull framework
RUN curl -1sLf 'https://dl.cloudsmith.io/public/mull-project/mull-stable/setup.deb.sh' | bash && \
    apt-get update && \
    apt-get install mull-15

ENV MULL_CONFIG=/app/mull.yml


RUN cd /app && \
    git clone https://github.com/sqlite/sqlite sqlite_mull && \
    cd sqlite_mull && \
    git checkout 0450236c6cb12447678f1f0442934aceae0d7421 && \
    ./configure --enable-all CC=clang-15 CFLAGS="-fexperimental-new-pass-manager -fpass-plugin=/usr/lib/mull-ir-frontend-15 -g" && \
    make

RUN update-alternatives --install /usr/bin/mull-runner mull-runner /usr/bin/mull-runner-15 1

WORKDIR /app/
ENTRYPOINT [ "./scripts/main.sh" ]
CMD ["/bin/bash"]