#!/bin/bash

# Remove the previous report.xml before generating a new one
rm $SE_PATH_WORKSPACE/report.xml
npm run test

if [ -f $SE_PATH_WORKSPACE/report.xml ]; then
  cp "$SE_PATH_WORKSPACE/report.xml" "$SE_PATH_UNIT_TESTS_REPORT"
else
  se_utils_cli debug_log "Missing unit test report file"
  se_utils_cli scenario_result status "FAIL"
  exit 0;
fi