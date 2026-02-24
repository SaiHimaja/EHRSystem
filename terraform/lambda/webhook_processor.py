import json
import os
import boto3
import uuid
from datetime import datetime

# Initialize AWS clients
dynamodb = boto3.resource('dynamodb')
sns = boto3.client('sns')

DYNAMODB_TABLE = os.environ.get('DYNAMODB_TABLE', 'LabResults')
SNS_TOPIC_ARN = os.environ.get('SNS_TOPIC_ARN')

def lambda_handler(event, context):
    try:
        # Parse the incoming webhook payload
        body = json.loads(event.get('body', '{}'))
        
        # Validation checks (simplified for example)
        if not body.get('patient_id') or not body.get('test_name') or not body.get('result'):
            return {
                'statusCode': 400,
                'body': json.dumps({'error': 'Missing required fields: patient_id, test_name, result'})
            }

        result_id = str(uuid.uuid4())
        timestamp = datetime.utcnow().isoformat()

        # Transform/prepare data for DynamoDB
        item = {
            'id': result_id,
            'patient_id': body['patient_id'],
            'test_name': body['test_name'],
            'result': body['result'],
            'timestamp': timestamp,
            'status': 'PROCESSED'
        }

        # Store in DynamoDB
        table = dynamodb.Table(DYNAMODB_TABLE)
        table.put_item(Item=item)

        # Publish notification to SNS
        if SNS_TOPIC_ARN:
            sns_message = {
                'patient_id': body['patient_id'],
                'test_name': body['test_name'],
                'result_id': result_id,
                'status': 'NEW_RESULT_AVAILABLE'
            }
            
            sns.publish(
                TopicArn=SNS_TOPIC_ARN,
                Message=json.dumps(sns_message),
                Subject=f"New Lab Result for Patient {body['patient_id']}"
            )

        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Result processed successfully',
                'result_id': result_id
            })
        }

    except Exception as e:
        print(f"Error processing webhook: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({'error': 'Internal server error processing webhook'})
        }
