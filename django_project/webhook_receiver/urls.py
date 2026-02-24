from django.urls import path
from . import views

urlpatterns = [
    path('sns-webhook/', views.sns_webhook, name='sns_webhook'),
]
