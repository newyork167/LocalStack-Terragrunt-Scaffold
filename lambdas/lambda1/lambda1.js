const { SQSClient, SendMessageCommand } = require('@aws-sdk/client-sqs');

// Determine if we're running in development (LocalStack) or production (AWS)
const isLocalStack = process.env.IS_LOCALSTACK === 'true';
const region = process.env.AWS_REGION || 'us-east-1';
const queueName = process.env.QUEUE2_NAME || 'queue-2';

// Configure AWS SDK based on environment
const sqsConfig = {
    region: region
};

if (isLocalStack) {
    sqsConfig.endpoint = 'https://localhost.localstack.cloud:4566';
    sqsConfig.credentials = {
        accessKeyId: 'test',
        secretAccessKey: 'test'
    };
}

const sqs = new SQSClient(sqsConfig);

// Build queue URL based on environment
const getQueueUrl = () => {
    if (isLocalStack) {
        return `https://localhost.localstack.cloud:4566/000000000000/${queueName}`;
    } else {
        return process.env.QUEUE2_URL || `https://sqs.${region}.amazonaws.com/${process.env.AWS_ACCOUNT_ID}/${queueName}`;
    }
};

exports.handler = async (event) => {
    console.log("Lambda 1 received event:", JSON.stringify(event, null, 2));

    try {
        // Extract filename from S3 SQS event
        for (const record of event.Records) {
            // Parse the SQS message body which contains the S3 event
            const s3Event = JSON.parse(record.body);
            console.log("S3 event:", JSON.stringify(s3Event, null, 2));

            // Extract filename from S3 event records
            for (const s3Record of s3Event.Records) {
                const filename = s3Record.s3.object.key;
                console.log("Processing filename:", filename);

                // Push filename to queue2
                const command = new SendMessageCommand({
                    QueueUrl: getQueueUrl(),
                    MessageBody: JSON.stringify({
                        filename: filename,
                        bucket: s3Record.s3.bucket.name,
                        timestamp: new Date().toISOString(),
                        environment: isLocalStack ? 'development' : 'production'
                    })
                });

                await sqs.send(command);
                console.log(`Successfully sent filename ${filename} to queue2 (${isLocalStack ? 'LocalStack' : 'AWS'})`);
            }
        }

        return {
            statusCode: 200,
            body: JSON.stringify('Successfully processed S3 event and sent to queue2'),
        };
    } catch (error) {
        console.error('Error processing event:', error);
        return {
            statusCode: 500,
            body: JSON.stringify('Error processing event'),
        };
    }
};
