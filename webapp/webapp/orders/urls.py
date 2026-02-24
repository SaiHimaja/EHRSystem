# orders/urls.py
from django.urls import path
from .views import CreateOrder, RegisterView, SimpleProfileView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('orders/', CreateOrder.as_view(), name='create-order'),
    path('profile/', SimpleProfileView.as_view(), name='simple-profile'),
]