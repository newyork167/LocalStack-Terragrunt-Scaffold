#!/bin/bash
# Make script executable with: chmod +x get_lambda_logs.sh

# Check if argument is provided
if [ $# -eq 0 ]; then
  # Default to lambda1 if no argument provided
  LAMBDA_NUM=1
else
  # Use the provided argument
  LAMBDA_NUM=$1
fi

# Set the log group name based on the lambda number
LOG_GROUP_NAME="/aws/lambda/lambda${LAMBDA_NUM}-local"

# Get the latest log stream for the specified lambda
LATEST_LOG_STREAM=$(awslocal logs describe-log-streams --log-group-name "$LOG_GROUP_NAME" | jq -r '.logStreams | max_by(.creationTime) | .logStreamName')

# Check if log stream was found
if [ -z "$LATEST_LOG_STREAM" ] || [ "$LATEST_LOG_STREAM" == "null" ]; then
  echo "No log streams found for $LOG_GROUP_NAME"
  exit 1
fi

echo "Getting logs for lambda${LAMBDA_NUM}-local from stream: $LATEST_LOG_STREAM"

# Get the log events
awslocal logs get-log-events --log-group-name "$LOG_GROUP_NAME" --log-stream-name "$LATEST_LOG_STREAM" | jq
