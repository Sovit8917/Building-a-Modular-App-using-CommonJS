#!/bin/bash

BACKUP_FILE="backup.tar.gz"

lessonId=$1
base=$2
token=$3

echo "verifying access"

cmd=$(curl --location "${base}/v2/code-projects/answering/code-backup-for-resume/${lessonId}" \
--header "Authorization: Bearer ${token}")

statusCode=$(echo "$cmd" | grep -o '"status_code":[0-9]*' | sed 's/"status_code"://')  

if [ "$statusCode" -ne 200 ]; then
    echo "Error $(echo "$cmd" | grep -o '"error":"[^"]*' | sed 's/"error":"//')"
    exit 1
fi

echo "extract"

urlForZip=$(echo "$cmd" | grep -o '"urlForZip":[^,]*' | sed 's/"urlForZip": "//' | sed 's/.*\(https.*\)".*/\1/')
echo $urlForZip

curl --location $urlForZip --output $BACKUP_FILE

tar -xvzf $BACKUP_FILE

npm install

rm $BACKUP_FILE
