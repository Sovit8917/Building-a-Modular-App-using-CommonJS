#!/bin/bash

TAR_FILE="backup"
IGNORE_FILE=".ignore"
JSON_FILE_BASE="jsonExtract"
JS_FILE="${JSON_FILE_BASE}.js"
JSON_FILE="${JSON_FILE_BASE}.json"

lessonId=$1
base=$2
token=$3

# check is allowed to submit
count=0

function compress {
  ((count++))
  if [ $count -eq 3 ]; then
  echo "compressing failed"
  exit 1;
  fi
  if tar --exclude-from ${IGNORE_FILE} -czf "${TAR_FILE}.tar.gz" .; then
    echo "Compressing successfull"

  else
    echo "Error: Compressing failed."
    sleep 3
    compress
  fi
}

echo "verifying access"

cmd=$(curl --location "${base}/v2/code-projects/answering/code-backup/${lessonId}" \
--header "Authorization: Bearer ${token}")

statusCode=$(echo "$cmd" | grep -o '"status_code":[0-9]*' | sed 's/"status_code"://')  

if [ "$statusCode" -ne 200 ]; then
    echo "Error in submitting $(echo "$cmd" | grep -o '"error":"[^"]*' | sed 's/"error":"//')"
    exit 1
fi

urlForZip=$(echo "$cmd" | grep -o '"urlForZip":[^,]*' | sed 's/"urlForZip": "//' | sed 's/.*\(https.*\)".*/\1/')
urlForJson=$(echo "$cmd" | grep -o '"urlForJson":[^,]*' | sed 's/"urlForJson": "//' | sed 's/.*\(https.*\)".*/\1/')

echo "curls result $statusCode urlForZip $urlForZip urlForJson $urlForJson"

# Attempt to extract the file excluding specific directories
echo "Compressing code"
compress

while IFS= read -r pattern || [ -n "$pattern" ]; do
  if [[ -z "$pattern" || "$pattern" == \#* ]]; then
    continue
  fi    
  if [[ "$pattern" == */ ]]; then
    EXCLUDE_ARGS+=" -path './${pattern%/}' -prune -o"
  elif [[ "$pattern" == *\** ]]; then
    EXCLUDE_ARGS+=" -name '$pattern' -prune -o"
  else
    EXCLUDE_ARGS+=" -name '$pattern' -prune -o"
  fi
done < "$IGNORE_FILE"

echo "var data = [" > $JS_FILE 
coma=false
eval "find . \( $EXCLUDE_ARGS -false \) -o -type f -print" | while IFS= read -r file; do
    if [ "$coma" = true ]; then
      echo "," >>$JS_FILE
    fi
    coma=true
    content=$(cat "$file")
    if [ -z "$content" ]; then
        echo "Warning: No content found for $file"
    else
       if [[ "$file" == *.json ]]; then          
            echo "{\"fileName\":\"$file\", \"content\":$content}" >> $JS_FILE
        elif [[ "$file" == *.js || "$file" == *.ts ]]; then 
            formatted_content=$(echo "$content" | sed 's/"/\\"/g; s/`/\\`/g; s/\$/\\$/g') 
            echo "{\"fileName\":\"$file\", \"content\":\`$formatted_content\`}" >> $JS_FILE
        else
         formatted_content=$(echo "$content" | sed 's/"/\\"/g; s/`/\\`/g') 
            echo "{\"fileName\":\"$file\", \"content\":\`$formatted_content\`}" >> $JS_FILE
        fi      
    fi
done
echo "]" >> $JS_FILE  
echo "const fs = require('fs');
const jsonData = JSON.stringify(data, null, 2); 
fs.writeFile('${JSON_FILE}', jsonData, (err) => {
    if (err) {
        console.error('Error writing to file', err);
    } else {
        console.log('JSON file has been created successfully.');
    }
});" >> $JS_FILE
node $JS_FILE

echo "Exporting your code"

backup=$(curl --location --request PUT $urlForZip \
--header "Content-Type: application/gzip" \
--data-binary "@$(pwd)/${TAR_FILE}.tar.gz")
echo "$(pwd)/${TAR_FILE}.tar.gz"
echo $backup

backupJson=$(curl --location --request PUT $urlForJson \
--header "Content-Type: application/json" \
--data-binary "@$(pwd)/${JSON_FILE}")
echo "saving successful"
echo $backupJson


rm ${TAR_FILE}.tar.gz
rm $JSON_FILE
rm $JS_FILE

sh .sphere-engine/run_tests.sh