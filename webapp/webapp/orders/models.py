import uuid
from django.db import models

# Create your models here.
class Order(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    patient_id = models.CharField(max_length=100)
    provider_id = models.CharField(max_length=100)
    status = models.CharField(max_length=50, default="RECEIVED")
    created_at = models.DateTimeField(auto_now_add=True)

   

    def __str__(self):
         return f"Order {self.id}"