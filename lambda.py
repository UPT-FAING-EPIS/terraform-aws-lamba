import base64
import json
import boto3
import decimal
import sys

sns = boto3.client("sns")
dynamo = boto3.resource('dynamodb')

def lambda_handler(event, context):
    
    item = None
    table = dynamo.Table('product')
    
    decoded_record_data = [base64.b64decode(record['kinesis']['data']) for record in event['Records']]
    deserialized_data = [json.loads(decoded_record) for decoded_record in decoded_record_data]

    with table.batch_writer() as batch_writer:
        for item in deserialized_data:
            product_id = item['product_id']
            fec = item['date_reg']
            item = item['item']
            
            batch_writer.put_item(                        
                Item = {
                            'id': product_id,
                            'date_reg': fec,
                            'item': item
                        }
            )
            
            if item == 'Raspberry Pi 4B':
                sns.publish(
                    TopicArn = 'arn:aws:sns:us-east-1:053280561951:topicProduct',    
                    Subject = 'Bienvenido al mundo del IoT',
                    Message = 'La última versión de tu Raspberry está en camino. Gracias por confiar en nosotros.'
                )