# AWS Infrastructure Diagram

This diagram illustrates how the various AWS resources in the project connect together, showing the flow of data and events between components.

```mermaid
graph TD
    %% Style definitions
    classDef s3 fill:#FF9900,stroke:#FF9900,color:white,stroke-width:2px
    classDef sqs fill:#6EBF49,stroke:#6EBF49,color:white,stroke-width:2px
    classDef lambda fill:#FF5252,stroke:#FF5252,color:white,stroke-width:2px
    classDef iam fill:#5F83BE,stroke:#5F83BE,color:white,stroke-width:2px

    %% Nodes
    Bucket1["S3 Bucket 1"]:::s3
    Bucket2["S3 Bucket 2"]:::s3

    Queue1["SQS Queue 1"]:::sqs
    Queue2["SQS Queue 2"]:::sqs
    Queue3["SQS Queue 3"]:::sqs

    Lambda1["Lambda Function 1"]:::lambda
    Lambda2["Lambda Function 2"]:::lambda
    Lambda3["Lambda Function 3"]:::lambda

    IAMRole["IAM Role"]:::iam
    IAMPolicy["IAM Policy"]:::iam

    %% Connections
    Bucket1 -->|"S3 Event: ObjectCreated"| Queue1
    Queue1 -->|"Event Source Mapping"| Lambda1
    Queue2 -->|"Event Source Mapping"| Lambda2
    Queue3 -->|"Event Source Mapping"| Lambda3

    Lambda1 -->|"Can send messages to"| Queue2
    Lambda2 -->|"Can process messages"| Queue2

    IAMRole -->|"Assumed by"| Lambda1
    IAMRole -->|"Assumed by"| Lambda2
    IAMRole -->|"Assumed by"| Lambda3

    IAMPolicy -->|"Attached to"| IAMRole

    %% Data flow explanation
    User["User/Client\n(Uploads file)"] -->|"PUT Object"| Bucket1

    %% subgraph "Data Flow"
    %%     direction LR
    %%     UploadFile["1. Upload file to S3"] --> TriggerNotification["2. S3 notification to SQS"] --> InvokeLambda1["3. Lambda1 processes message"] --> SendToQueue2["4. Lambda1 sends message to Queue2"] --> InvokeLambda2["5. Lambda2 processes message"] --> CompleteProcessing["6. Processing complete"]
    %% end
```

## Infrastructure Flow Description

1. **File Upload Trigger**:
   - A user uploads a file to S3 Bucket 1
   - S3 generates an ObjectCreated event

2. **Event Processing**:
   - The S3 event notification sends a message to SQS Queue 1
   - Lambda 1 is triggered by the message in Queue 1 through an event source mapping
   - Lambda 1 processes the message and can optionally send a message to Queue 2
   - Lambda 2 is triggered by messages in Queue 2
   - Lambda 3 is triggered by messages in Queue 3

3. **IAM Permissions**:
   - All Lambda functions assume the Lambda execution IAM role
   - The IAM policy attached to the role grants permissions for the Lambda functions to interact with SQS queues

## Environment-specific Configuration

The infrastructure is deployed with environment-specific configurations:

- **Local Environment**: Uses LocalStack for local development and testing
- **Production Environment**: Uses actual AWS services with appropriate credentials

Each environment maintains separate resources with environment-specific naming conventions.
