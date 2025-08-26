from __future__ import absolute_import, unicode_literals
import os
from celery import Celery

redis_url = os.getenv("REDIS_URL", "redis://localhost:6379/0")
project_name = os.getenv("PROJECT_NAME", "shadai")

app = Celery(project_name, broker=redis_url, backend=redis_url, include=["app.tasks"])

app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="UTC",
    enable_utc=True,
)
