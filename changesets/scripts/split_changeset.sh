#!/usr/bin/env bash

input_file="$1"

# Named ways
xmllint --xpath '//modify/way/tag[@k="name"]/@v' "$input_file" | sort -u | sed 's/ v="//g' | sed 's/"//g' > names.txt

while read -r name; do
  timestamp=$(date -Iseconds -u)
  xmllint_string="//modify/way[tag[@k='name' and @v=\"$name\"]]"
  {
    head -n 4 "$input_file"
    xmllint --xpath "${xmllint_string}" "$input_file"
    echo "  </modify>"
    echo "</osmChange>"
  } > "..//${timestamp}_${name// /_}.osc"
done < names.txt

rm names.txt

# Unnamed ways by ref
xmllint --xpath '//modify/way[not(tag[@k="name"])]/tag[@k="ref"]/@v' "$input_file" | sort -u | sed 's/ v="//g' | sed 's/"//g' > refs.txt

while read -r ref; do
  timestamp=$(date -Iseconds -u)
  xmllint_string="//modify/way[tag[@k='ref' and @v=\"$ref\"]]"

  {
    head -n 4 "$input_file"
    xmllint --xpath "${xmllint_string}" "$input_file"
    echo "  </modify>"
    echo "</osmChange>"
  } > "../${timestamp}_${ref// /_}.osc"
done < refs.txt

rm refs.txt
#rm "$input_file"
 