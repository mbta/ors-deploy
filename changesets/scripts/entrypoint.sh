#!/usr/bin/env bash

search_key=""
search_value=""
cached=false
modify_string="hgv=no to =yes hgv=destination to =yes name!=* add name=Other"

escape_spaces() {
  echo "${1// /\\ }"
}

USAGE_STRING="Correct usage: generate_changeset.sh --search-key \"<search key>\" --search-value \"<search value>\"\n generate_changeset.sh --config-file \"<config file>\""
OPTSTRING="f:k:v:c"
LONGOPTSTRING="config-file:,search-key:,search-value:,cached"

# note: this usage of `getopt` is not compatible with the `/usr/bin/getopt` provided by macos
if ! ARGS=$(getopt -o "$OPTSTRING" --long "$LONGOPTSTRING" -- "$@"); then
  echo "Failed to parse args"
  printf "$USAGE_STRING"
  exit 1
fi

eval set -- "$ARGS"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--config-file)
      shift
      config=$(escape_spaces "$1")
      shift
      ;;
    -k|--search-key)
      shift
      search_key=$(escape_spaces "$1")
      shift
      ;;
    -v|--search-value)
      shift
      search_value=$(escape_spaces "$1")
      shift
      ;;
    -c|--cached)
      shift
      cached=true
      shift
      ;;
    --)
      shift
      break
      ;;
    *)
      echo "Unknown option: $1"
      printf "$USAGE_STRING"
      exit 1
      ;;
  esac
done

if [[ -z "$search_key" && -z "$config" ]]; then
  echo "Search key not found. Please provide in the format of -k \"<search key>\" or --search-key \"<search key>\"";
  exit 1
fi

if [[ -z "$search_value" && -z "$config" ]]; then
  echo "Search value not found. Please provide in the format of -v \"<search value>\" or --search-value \"<search value>\"";
  exit 1
fi

if [[ -z "$config" && -z "$search_key" ]]; then
  echo "Search config not found. Please provide in the format of -f \"<config file>\" or lookup by key and value"
  exit 1
fi

if [[ "$cached" = true ]]; then
  echo "Using existing files/data.osm file"
else
  echo "Downloading osm data"
  wget https://mbta-map-tiles.s3.us-east-1.amazonaws.com/data/osm/massachusetts-latest.osm.pbf -O files/data.osm.pbf

  echo "Converting osm.pbf file to o5m format"
  osmconvert files/data.osm.pbf -o=files/data.o5m
fi

osmfilter files/data.o5m --ignore-dependencies --keep= --keep-ways="hgv=no or hgv=destination" --drop="name=Storrow\ Drive or amenity=" -o=tmp/no-hgv.o5m

if [[ "$config" ]]; then
  printf "Filtering OSM data for ways with %s\n $config"
  osmfilter tmp/no-hgv.o5m --parameter-file="$config" --ignore-dependencies -o=tmp/filtered.o5m
else
  printf "Filtering OSM data for ways with %s\n $search_key=$search_value"
  osmfilter tmp/no-hgv.o5m --ignore-dependencies --keep-ways="$search_key=$search_value" -o=tmp/filtered.o5m
fi

printf "Modifying filtered OSM tags with %s\n" "$modify_string"
osmfilter tmp/filtered.o5m --modify-tags="$modify_string" --drop-version -o=tmp/modified.o5m

timestamp=$(date -Iseconds -u)
changeset_name="$timestamp"_changeset.osc

printf "Creating changeset file: %s\n" "$changeset_name"

osmconvert tmp/filtered.o5m tmp/modified.o5m --diff -o="$changeset_name"

rm -rf tmp/
