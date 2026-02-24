import json
import requests
from django.http import HttpResponse, JsonResponse
from django.views.decorators.csrf import csrf_exempt
from .models import LabResult

@csrf_exempt
def sns_webhook(request):
    if request.method == 'POST':
        try:
            # SNS sends HTTP POST requests with a JSON body
            payload = json.loads(request.body)
            message_type = request.headers.get('x-amz-sns-message-type')

            if message_type == 'SubscriptionConfirmation':
                # Confirm the SNS subscription by requesting the SubscribeURL
                subscribe_url = payload.get('SubscribeURL')
                if subscribe_url:
                    requests.get(subscribe_url)
                return HttpResponse(status=200)

            elif message_type == 'Notification':
                # Process the actual notification message
                message = json.loads(payload.get('Message', '{}'))
                
                # Extract fields from the message
                patient_id = message.get('patient_id')
                test_name = message.get('test_name')
                result_id = message.get('result_id')
                status = message.get('status', 'RECEIVED')

                if result_id and patient_id:
                    # Save to database
                    LabResult.objects.create(
                        result_id=result_id,
                        patient_id=patient_id,
                        test_name=test_name,
                        status=status
                    )
                return HttpResponse(status=200)

        except json.JSONDecodeError:
            return JsonResponse({'error': 'Invalid JSON Payload'}, status=400)
        except Exception as e:
            # Catch all for debugging
            return JsonResponse({'error': str(e)}, status=500)

    return HttpResponse(status=405)
