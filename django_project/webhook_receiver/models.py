from django.db import models

class LabResult(models.Model):
    result_id = models.CharField(max_length=100, unique=True)
    patient_id = models.CharField(max_length=100)
    test_name = models.CharField(max_length=200)
    status = models.CharField(max_length=50)
    received_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"{self.test_name} for {self.patient_id}"
