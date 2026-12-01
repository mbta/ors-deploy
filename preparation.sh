#!/usr/bin/env bash
set -e

mv files/data.osm.pbf original.pbf
osmconvert -v original.pbf --parameter-file=/parameter-file -o=files/data.o5m
rm original.pbf

mv files/data.o5m original.o5m
changeset_string=$(echo ./changesets/*.osc)

osmconvert -v original.o5m $changeset_string -o=files/data.osm.pbf
rm original.o5m
