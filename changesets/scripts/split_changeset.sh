#!/usr/bin/env bash

input_file="$1"

safe_filename_component() {
  local component
  component=$(printf '%s' "$1" | sed 's/[^A-Za-z0-9._-]/_/g; s/[. ]*$//')
  printf '%s' "${component:-unnamed}"
}

# Named ways
xmllint --xpath '//modify/way/tag[@k="name"]/@v' "$input_file" | sort -u | sed 's/ v="//g' | sed 's/"//g' > names.txt

while read -r name; do
  timestamp=$(date -u +'%Y-%m-%dT%H-%M-%SZ')
  xmllint_string="//modify/way[tag[@k='name' and @v=\"$name\"]]"
  safe_name=$(safe_filename_component "$name")
  {
    head -n 4 "$input_file"
    xmllint --xpath "${xmllint_string}" "$input_file"
    echo "  </modify>"
    echo "</osmChange>"
  } > "../${timestamp}_${safe_name}.osc"
done < names.txt

rm names.txt

# Unnamed ways by ref
xmllint --xpath '//modify/way[not(tag[@k="name"])]/tag[@k="ref"]/@v' "$input_file" | sort -u | sed 's/ v="//g' | sed 's/"//g' > refs.txt

while read -r ref; do
  timestamp=$(date -u +'%Y-%m-%dT%H-%M-%SZ')
  xmllint_string="//modify/way[tag[@k='ref' and @v=\"$ref\"]]"
  safe_ref=$(safe_filename_component "$ref")

  {
    head -n 4 "$input_file"
    xmllint --xpath "${xmllint_string}" "$input_file"
    echo "  </modify>"
    echo "</osmChange>"
  } > "../${timestamp}_${safe_ref}.osc"
done < refs.txt

rm refs.txt
rm "$input_file"
 