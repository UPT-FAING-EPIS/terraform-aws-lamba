import boto3
import json
from datetime import datetime
import calendar
import random
import time
import uuid
import sys
import pytz

tz_lima = pytz.timezone('America/Lima')

nombre_stream = 'streamProduct'
list_product = ['Laptop', 'Celular', 'Computadora','Bicicleta','Tablet','Raspberry Pi 4B','Echo Dot 3gen','Reloj','USB 64GB','TV','Play Station 4','Parlante','Libro AWS','Funko Forest Gump']

kinesis = boto3.client('kinesis')

def put_to_stream(kinesis):
    datetime_lima = datetime.now(tz_lima)
    record = {
        'product_id': str(uuid.uuid4()),
        'date_reg': datetime_lima.strftime("%Y-%m-%d %H:%M:%S"),
        'item': random.choice(list_product)
    }
    print(record)
    kinesis.put_record(
        StreamName = nombre_stream,
        Data = json.dumps(record),
        PartitionKey = str(uuid.uuid4())
    )

i = 0
while i < 20:
    i += 1
    put_to_stream(kinesis)
    time.sleep(.3)