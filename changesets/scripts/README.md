# Changeset Generation Script

The changesets were created to get the ways for all "problem" roads where heavy vehicles are generally not allowed to go (hgv = no | destination), but dispatchers have identified as roads potentially needing to be used for unplanned detours. The roads grabbed the chosen filter will be reassigned to hgv=yes for this purpose.

Script is meant to automate the creation of changeset files to keep track of changes made to Open
Street Map data. Script builds a dockerfile with `osmctools` to perform operations on OSM data.
`.osc` changeset files in `/changesets` will be applied to the OSM data when `ors-deploy` is deployed.
Generated filenames use Windows-compatible characters.

The `filters.txt` osmfilter config is meant to take the guesswork out of which changesets are needed. It may need to be updated as road names change, or new hgv properties are used.

## Usage

By pre-determined osmfilter config file:
`$ bash generate_changeset.sh -f "filters.txt"`

OR one-by-one key-value filters
`$ bash generate_changeset.sh --search-key "<key>" --search-value "<value>"`

## Command line args

| Arg                               | Required | Default | Example                        | Description |
| --------------------------------- | -------- | ------- | ------------------------------ | ----------- |
| Configuration `-f, --config-file  | false    | N/A     | `-f "filters.txt"`              | osmfilter config file |
| Search Key `-k, --search-key`     | false     | N/A      | `-k short_name`               | Field to filter `data.osm.pbf` data. Must be a field present on way Nodes. Note: can use `-k short_name!` to negate value provided. |
| Search Value `-v, --search-value` | false     | N/A      | `-v "VFW Parkway"`            | Value, used in combination with `-k` to filter ways within `data.osm.pbf` file |
| Cached `-c, --cached`             | false    | `false`  | `-c`                          | If provided, will attempt to re-use existing `data.osm.pbf` file |

# Split Changeset Script

Script to split up a changeset by name and create an individual changeset for each name. Unnamed ways are grouped by reference. This makes evaluating whether the generated changeset is composed of the roads we are interested in. Output filenames are sanitized for Windows compatibility.

## Usage

`$ bash split_changeset.sh ../<changeset file name>`

note: this will delete the input file since its contents have been replaced by the split out files.
