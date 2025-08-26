from .celery import app


@app.task
def example_task(message: str):
    return f"Task completed: {message}"
