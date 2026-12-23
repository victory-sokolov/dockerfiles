import os

from celery import Celery

app = Celery(
    'celery_main',
    broker=os.environ['CELERY_BROKER_URL'],
    backend='rpc://',
    include=['celery_main.task_receiver']
)
