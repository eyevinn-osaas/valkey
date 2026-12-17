FROM ubuntu:24.04 AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .
RUN make
RUN make install

FROM ubuntu:24.04
RUN mkdir /data
VOLUME /data
WORKDIR /data

COPY --from=build /usr/local/bin/ /usr/local/bin/
COPY --from=build /src/valkey.conf /etc/valkey.conf
COPY --chmod=755 --from=build /src/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

EXPOSE 6379
ENTRYPOINT [ "/usr/local/bin/docker-entrypoint.sh" ]
