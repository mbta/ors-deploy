ARG OPEN_ROUTE_SERVICE_VERSION=10.1.1

FROM --platform=$BUILDPLATFORM openrouteservice/openrouteservice:v${OPEN_ROUTE_SERVICE_VERSION} AS data-builder

RUN <<EOT
apk add osmctools --repository=https://dl-cdn.alpinelinux.org/alpine/edge/testing
wget https://mbta-map-tiles.s3.us-east-1.amazonaws.com/data/osm/massachusetts-latest.osm.pbf -O files/data.osm.pbf
EOT

COPY preparation.sh /preparation.sh
COPY parameter-file /parameter-file
COPY changesets/*.osc changesets/
RUN /preparation.sh

FROM --platform=$BUILDPLATFORM openrouteservice/openrouteservice:v${OPEN_ROUTE_SERVICE_VERSION} AS graph-builder

COPY build-graphs.sh /build-graphs.sh
COPY ors-config.yml /home/ors/config/ors-config.yml
COPY --from=data-builder /home/ors/files/data.osm.pbf /home/ors/files/data.osm.pbf
RUN bash /build-graphs.sh

FROM openrouteservice/openrouteservice:v${OPEN_ROUTE_SERVICE_VERSION} AS runtime

RUN apk upgrade --no-cache -f --purge

COPY --from=graph-builder /home/ors/graphs /home/ors/graphs
COPY ors-config.yml /home/ors/config/ors-config.yml
