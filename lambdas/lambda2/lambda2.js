exports.handler = async (event) => {
    console.log("Lambda 2 received event:", JSON.stringify(event, null, 2));
    return {
        statusCode: 200,
        body: JSON.stringify('Hello from Lambda 2'),
    };
};
