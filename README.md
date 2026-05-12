[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/_NW1hHCY)
[![Open in Codespaces](https://classroom.github.com/assets/launch-codespace-2972f46106e565e64193e422d61a12cf1da4916b45550586e14ef0a7c637dd04.svg)](https://classroom.github.com/open-in-codespaces?assignment_repo_id=19704987)
# SESION DE LABORATORIO N° 07: Ingesta y Transformación datos en una base de datos No SQL en AWS mediante una función Lambda

### Nombre: Jaime Elias Flores Quispe

## OBJETIVOS
  * Desarrolla una solución de inteligencia de negocios de ingesta y transforme datos para un datalake.

## REQUERIMIENTOS
  * Conocimientos: 
    - Bash o Powershell.
    - AWS CLI.
  * Hardware:
    - Virtualization activada en el BIOS.
    - CPU SLAT-capable feature.
    - Al menos 4GB de RAM.
  * Software:
    - Docker Desktop 
    - AWS CLI
      
## CONSIDERACIONES INICIALES
  * Obtener y copiar los valores de acceso a nube (CLOUD ACCESS - AWS CLI) ubicados en el curso de LEARNER LAB de AWS Academy
    ```
    [default]
    aws_access_key_id=.....
    aws_secret_access_key=....
    aws_session_token=......
    ```
  * Clonar el repositorio mediante git para tener los recursos necesarios en una ubicación que no sea del sistema.
  * Colocar su nombre en el archivo
  * La arquitectura a desarrollar es la siguiente:

![image](https://github.com/user-attachments/assets/77d601a9-8b42-4558-9301-7cb71dc35bbf)

    
## DESARROLLO

1. Iniciar la aplicación Powershell o Windows Terminal en modo administrador

2. En el terminal, ejecutar el siguiente comando para crear la carpeta y archivos de conexion a AWS
```Powershell
md $env:USERPROFILE\.aws
New-Item -Path $env:USERPROFILE\.aws -Name credentials -ItemType File
New-Item -Path $env:USERPROFILE\.aws -Name config -ItemType File
```
3. En el terminal, ejecutar el siguiente comando para editar el archivo de credenciales.
```Powershell
notepad $env:USERPROFILE\.aws\credentials
```
> Pegar los valores previamente obtenidos CLOUD ACCESS - AWS CLI y guardar los cambios en el archivos

4. En el terminal, ejecutar el siguiente comando para editar el archivo de configuracion.
```Powershell
notepad $env:USERPROFILE\.aws\config
```

5. Pegar el siguiente contenido y guardar los cambios.
```
[default]
region=us-east-1
```
6. Cerrar y volver a abrir el terminal de Powershell

7. En el terminal, ejecutar el siguiente comando para crear un nuevo servicio Kinesis DataStream en AWS.
```Bash
aws cloudformation create-stack --stack-name Stack-Kinesis-DynamoDB --template-body file://Kinesis-DynamoDB.yaml
```

8. En el terminal, para verificar la creación del bucket ejecutar los siguientes comandos:
```Bash
aws dynamodb list-tables
aws kinesis list-streams
aws cloudformation list-stacks
```
> Nota: se debera visualizar 1. Tabla: product, 2. Stream: streamProduct, 3. Cloudformation: Stack-Kinesis-DynamoDB

9. En el terminal, proceder a crear un tópico en el servicio SNS (Simple Notification Service) con el siguiente comando.
```Bash
aws sns create-topic --name topicProduct
```
> El resultado debera ser similar al siguiente, buscar y anotar el valor de [numero_topico]
```JSon
{
    "TopicArn": "arn:aws:sns:us-east-1:[053280561951]:topicProduct"
}
```

10. En el Terminal, ejecutar el siguiente comando para crear la suscripción al tópico con su cuenta de correo electrónico. Reemplazar los valores: [053280561951] por el numero obtenido en el paso anterior y [cuenta_email] por su cuenta de correo electrónico.
```Bash
aws sns subscribe --topic-arn arn:aws:sns:us-east-1:[053280561951]:topicProduct --protocol email --notification-endpoint [jf2021070309]@virtual.upt.pe
```

11. En el Terminal, ejecutar el siguiente comando para revisar la creación de la suscripcion.
```Bash
aws sns list-subscriptions-by-topic --topic-arn arn:aws:sns:us-east-1:[053280561951]:topicProduct
```
> El resultado debera ser similar al siguiente, esta pendiente la confirmación por correo electrónico. Para esto revise su cuenta de correo y acepte la invitación a la suscripción del tópico de AWS. Luego volver a lanzar el comando para verificar que no esta pendiente la confirmación.
```JSon
    "Subscriptions": [
        {
            "SubscriptionArn": "PendingConfirmation",
            "Owner": "505411749563",
            "Protocol": "email",
```
![alt text](image-1.png)

![alt text](image-2.png)

12. En el terminal, proceder a ejecutar el siguiente comando, para obtener el rol de usuario que se utilizara para la comunicación entre los servicios S3 y Data Firehose
```Bash
aws iam get-role --role-name LabRole
```
> El resultado debera ser similar al siguiente, buscar y anotar el valor de "arn:aws:iam::[numero_identificacion]:role/LabRole"
```JSon
"Role": {
        "Path": "/",
        "RoleName": "LabRole",
        "RoleId": "AROAXLLHDI25QPA6H2SBJ",
        "Arn": "arn:aws:iam::505411749563:role/LabRole",
        "CreateDate": "2024-06-15T16:23:03+00:00",
        "AssumeRolePolicyDocument": {
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Effect": "Allow",
                    "Principal": {
                        "AWS": "arn:aws:iam::[numero_identificacion]:role/LabRole",
                        "Service": [
                            "logs.amazonaws.com",
```

13. Abrir Visual Studio Code, apuntando a la carpeta clonada del laboratorio o utilizacion la sentencia ```code .```
    
14. En el VS Code, crear el archivo lambda.py, con el siguiente contenido.
```Python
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
                    TopicArn = 'arn:aws:sns:us-east-1:[numero_topico]:topicProduct',    
                    Subject = 'Bienvenido al mundo del IoT',
                    Message = 'La última versión de tu Raspberry está en camino. Gracias por confiar en nosotros.'
                )
```
> Donde [numero_topico]: Es el valor del numero de tópico anteriormente obtenido.

15. En el VS Code, crear el archivo WriteKinesisProduct.py, con el siguiente contenido.
```Python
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
```

16. En el Terminal, proceder a comprimir el archivo con el siguiente comando:
```Bash
zip WriteDynamoDBSendSNS.zip lambda.py
```

17. En el Terminal, proceder a crear la funcion Lambda con el siguiente comando:
```Bash
aws lambda create-function --function-name WriteDynamoDBSendSNS --runtime python3.9 --zip-file fileb://WriteDynamoDBSendSNS.zip --handler lambda.lambda_handler --role arn:aws:iam::053280561951:role/LabRole

```

> Donde [numero_identificacion]: Es el numero obtenido anteriormente asociado al rol
> El resultado deberá ser similar al siguiente
```JSon
{
    "FunctionName": "WriteDynamoDBSendSNS",
    "FunctionArn": "arn:aws:lambda:us-east-1:505411749563:function:WriteDynamoDBSendSNS",
    "Runtime": "python3.9",
    "Role": "arn:aws:iam::[numero_identificacion]:role/LabRole",
    "Handler": "lambda.lambda_handler",
    "CodeSize": 804,
    "Description": "",
    "Timeout": 3,
    "MemorySize": 128,
    "LastModified": "2024-11-06T01:05:20.485+0000",
    "CodeSha256": "7byxPSZN5SklO3n08Z/OLVkuCSPemRgjIe5Cz9dAPI8=",
    "Version": "$LATEST",
    "TracingConfig": {
        "Mode": "PassThrough"
    },
    "RevisionId": "fdc3e137-3315-4cb1-a5a2-2820247bec3f",
    "State": "Pending",
    "StateReason": "The function is being created.",
    "StateReasonCode": "Creating",
    "PackageType": "Zip",
    "Architectures": [
        "x86_64"
    ],
    "EphemeralStorage": {
        "Size": 512
    },
    "SnapStart": {
        "ApplyOn": "None",
        "OptimizationStatus": "Off"
    },
    "RuntimeVersionConfig": {
        "RuntimeVersionArn": "arn:aws:lambda:us-east-1::runtime:57e9dce4a928fd5b7bc1015238a5bc8a9146f096d69571fa4219ed8a2e76bfdf"
    },
    "LoggingConfig": {
        "LogFormat": "Text",
        "LogGroup": "/aws/lambda/WriteDynamoDBSendSNS"
    }
}
```
18. En el Terminal, para verificar la creación de la funcion Lambda, ejecutar el siguiente:
```Bash
 aws lambda list-functions
```
> El resultado deberá ser similar al siguiente
```JSon

        {
            "FunctionName": "WriteDynamoDBSendSNS",
            "FunctionArn": "arn:aws:lambda:us-east-1:505411749563:function:WriteDynamoDBSendSNS",
            "Runtime": "python3.9",
            "Role": "arn:aws:iam::[numero_identificacion]:role/LabRole",
            "Handler": "lambda.lambda_handler",
            "CodeSize": 804,
            "Description": "",
            "Timeout": 3,
            "MemorySize": 128,
            "LastModified": "2024-11-06T01:05:20.485+0000",
            "CodeSha256": "7byxPSZN5SklO3n08Z/OLVkuCSPemRgjIe5Cz9dAPI8=",
            "Version": "$LATEST",
            "TracingConfig": {
                "Mode": "PassThrough"
            },
            "RevisionId": "d70c372b-eb79-4d62-b77a-3d7fde8853a0",
            "PackageType": "Zip",
            "Architectures": [
                "x86_64"
            ],
            "EphemeralStorage": {
                "Size": 512
            },
            "SnapStart": {
                "ApplyOn": "None",
                "OptimizationStatus": "Off"
            },
            "LoggingConfig": {
                "LogFormat": "Text",
                "LogGroup": "/aws/lambda/WriteDynamoDBSendSNS"
            }
        },
```

19. En el Terminal, para verificar la creación de la funcion Lambda, ejecutar el siguiente:
```Bash
aws lambda create-event-source-mapping --function-name WriteDynamoDBSendSNS --event-source arn:aws:kinesis:us-east-1:053280561951:stream/streamProduct --batch-size 100 --starting-position LATEST


```
> Donde: [numero_stream]: es el numero del Kinesis Data Stream creado anteriormente.
> El resultado deberá ser similar al siguiente
{
    "UUID": "bd2b92e3-23c9-4943-8e89-c13f03f41747",
    "StartingPosition": "LATEST",
    "BatchSize": 100,
    "MaximumBatchingWindowInSeconds": 0,
    "ParallelizationFactor": 1,
    "EventSourceArn": "arn:aws:kinesis:us-east-1:[numero_stream]:stream/streamProduct",
    "FunctionArn": "arn:aws:lambda:us-east-1:505411749563:function:WriteDynamoDBSendSNS",
    "LastModified": "2024-11-05T20:09:49.397000-05:00",
    "LastProcessingResult": "No records processed",
    "State": "Creating",
    "StateTransitionReason": "User action",
    "DestinationConfig": {
        "OnFailure": {}
    },
    "MaximumRecordAgeInSeconds": -1,
    "BisectBatchOnFunctionError": false,
    "MaximumRetryAttempts": -1,
    "TumblingWindowInSeconds": 0,
    "FunctionResponseTypes": [],
    "EventSourceMappingArn": "arn:aws:lambda:us-east-1:505411749563:event-source-mapping:bd2b92e3-23c9-4943-8e89-c13f03f41747"
}

20. En el Terminal, proceder a ejecutar el archivo python creado con el siguiente comando:
```Bash
python WriteKinesisProduct.py
```
> El resultado se visualizará similar al siguiente:
```Bash
{'product_id': '227ad17f-9106-413f-a3da-f79f61b12e45', 'date_reg': '2024-11-05 20:26:47', 'item': 'Raspberry Pi 4B'}
{'product_id': '5385aca0-f820-4a85-8294-552d51ce9fe6', 'date_reg': '2024-11-05 20:26:48', 'item': 'Bicicleta'}
{'product_id': '31850f6b-41e0-452b-a50a-6255b65816e9', 'date_reg': '2024-11-05 20:26:49', 'item': 'Libro AWS'}
{'product_id': '025463d4-c1a6-438f-a9d2-cb89a1c8fd23', 'date_reg': '2024-11-05 20:26:49', 'item': 'Libro AWS'}
{'product_id': '313744ee-9644-4bea-9583-e0bdcde2047e', 'date_reg': '2024-11-05 20:26:50', 'item': 'Play Station 4'}
{'product_id': 'e0366545-c9fb-4309-9c7c-465ce94f5d51', 'date_reg': '2024-11-05 20:26:50', 'item': 'Libro AWS'}
{'product_id': '2f314c85-bf59-46c3-a36c-715a36fa978c', 'date_reg': '2024-11-05 20:26:50', 'item': 'Libro AWS'}
{'product_id': 'db5356df-f749-499f-88b5-7e8bdc7592d6', 'date_reg': '2024-11-05 20:26:51', 'item': 'Bicicleta'}
{'product_id': '5a114484-c60f-4aec-8ea9-59ef6a356b8b', 'date_reg': '2024-11-05 20:26:51', 'item': 'Tablet'}
{'product_id': '645e6720-c42f-483f-bb27-f639fbd4d590', 'date_reg': '2024-11-05 20:26:52', 'item': 'Bicicleta'}
{'product_id': '5102729d-3928-40e1-8fab-0ae5a2d29813', 'date_reg': '2024-11-05 20:26:52', 'item': 'TV'}
{'product_id': 'eeb2a9aa-de65-4793-aad9-cbe17ae867c2', 'date_reg': '2024-11-05 20:26:53', 'item': 'Tablet'}
{'product_id': '201769d5-153d-47a2-886e-9c8187903c9b', 'date_reg': '2024-11-05 20:26:53', 'item': 'TV'}
{'product_id': '267f1a70-c000-4998-99ec-8cc989dbe215', 'date_reg': '2024-11-05 20:26:53', 'item': 'Bicicleta'}
{'product_id': 'eee94bfe-35d4-4fbd-b2ca-ca8704843e3f', 'date_reg': '2024-11-05 20:26:54', 'item': 'Raspberry Pi 4B'}
{'product_id': 'b5ce4c1e-8ad3-464b-9730-bb9088f6636e', 'date_reg': '2024-11-05 20:26:54', 'item': 'Reloj'}
{'product_id': '95718d5c-812a-4dc1-b7b8-08b7d77fe8b9', 'date_reg': '2024-11-05 20:26:55', 'item': 'Raspberry Pi 4B'}
{'product_id': 'a70b061d-eaa0-4818-af00-db266d12f1b2', 'date_reg': '2024-11-05 20:26:55', 'item': 'Echo Dot 3gen'}
{'product_id': '3b7cb709-2665-449c-9675-f8d7215d4d60', 'date_reg': '2024-11-05 20:26:56', 'item': 'Echo Dot 3gen'}
{'product_id': '74688508-12c9-4563-8681-fdb450db3ab1', 'date_reg': '2024-11-05 20:26:56', 'item': 'Raspberry Pi 4B'}
```

21. En un nuevo Terminal, esperar 5 minutos y proceder a ejecutar el siguiente comando para revisar que los productos seregitraron en la base de datos:
```Bash
aws dynamodb scan --table-name product
```
> El resultado deberá similar al siguiente
```JSon
"Items": [
        {
            "id": {
                "S": "cd3132e3-0542-4647-858c-f0cf9151f49b"
            },
            "date_reg": {
                "S": "2024-11-05 20:14:00"
            },
            "item": {
                "S": "Celular"
            }
        },
        {
            "id": {
                "S": "db5356df-f749-499f-88b5-7e8bdc7592d6"
            },
            "date_reg": {
                "S": "2024-11-05 20:26:51"
            },
            "item": {
                "S": "Bicicleta"
            }
        },
        {
            "id": {
                "S": "18772dd3-b96c-407e-8b94-17d70130393c"
            },
            "date_reg": {
                "S": "2024-11-05 20:14:01"
            },
            "item": {
                "S": "Tablet"
            }
        },
        {
            "id": {
                "S": "f6d19b4c-312a-42a4-a1a7-5c756eda9014"
            },
            "date_reg": {
                "S": "2024-11-05 20:14:03"
            },
            "item": {
                "S": "TV"
            }
        },
```

22. En el Terminal, verificar que entre los resultados aparezca el valor Raspberry Pi 4b, luego verificar en la cuenta de correo configurada, si se recibio un mensaje similar a la imagen
![alt text](image.png)

![image](https://github.com/user-attachments/assets/1aca1880-5601-4c58-9ef5-564e0685a838)

![alt text](image-3.png)

23. En el Terminal, guardar y subir todos los cambios y evidencias, y proceder a eliminar los recursos utilizados con el siguiente comando.
```Bash
aws lambda delete-function --function-name WriteDynamoDBSendSNS
aws sns delete-topic --topic-arn arn:aws:sns:us-east-1:[053280561951]:topicProduct
aws cloudformation delete-stack --stack-name Stack-Kinesis-DynamoDB
```

## ACTIVIDAD
1. Editar este archivo y colocar el token donde corresponda.
2.Crear una carpeta infra, y dentro de esta crear un script Terraform (main.tf) para realizar la creación del servicio Kinesis Data Stream, Dynamodb, SNS y Lambda, con las mismas caracteristicas de los servicios creados en el laboratorio.
3. Crear una automatización (.github/workflows/deploy-infra.yml) para ejecutar el script de Terraform y desplegar la infraestructura, incluir el analisis de costos, la revisión de vulnerabilidades y la generación del diagrama respectivo.
4. Crear una automatización (.github/workflows/publish-release.yml) para generar el release de la verión respectiva.
