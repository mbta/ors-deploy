# ORS Deploy

This repo contains config files for the MBTA's OpenRouteService
instance, and will eventually also contain deploy scripts and CI/CD.

## Run Locally

Clone this repo, and ensure that you have docker running. Build an
image containing the latest [OpenSteetMaps data from
Geofabrik](http://download.geofabrik.de/north-america/us-northeast-latest.osm.pbf)
by running

    docker build . -t ors --no-cache

(This will take a while, because one of its steps involves downloading
a fairly large file from Geofabrik)

(`--no-cache` is required to get the latest OpenStreetMap data)

Run that container so that it's ready to serve traffic with

    docker run --name ors -p 8082:8082 --rm ors

It will typically take a while to start. Check its status with

    curl http://localhost:8082/ors/v2/health

## Troubleshooting

1. If the build is failing, and you're unsure what's causing it, try running each stage separately.

- `docker build --target data-builder -t ors-data .`
- `docker build --target graph-builder -t ors-graphs .`
- `docker build --target runtime -t ors .`

2. If there is a problem with changesets being applied, try regenerating them using the following in the `scripts` directory

- `bash generate_changeset.sh -f "filters.txt"`

3. If it would be helpful to actually look up height or hgv restrictions, or would like to see all properties by way id, use https://overpass-turbo.eu/

Zoom in on the area of interest and use the "Wizard" to generate with simple filters like `hgv=no` or `name=Devine Road` or `massgis:way_id=208556`.

4. If the build is running out of memory locally, you will likely need to increase the memory limit of containers in your docker or colima settings. Verify that the memory limit is what you set via `docker info --format '{{.MemTotal}}'`, as sometimes the terminal or docker may need restarting.
