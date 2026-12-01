# PLANTED FINDING (container / Trivy): end-of-life base image (Debian buster,
# Python 3.8) and the container runs as root (no USER instruction).
# The fix PR should move to a current slim image and add a non-root user.
FROM python:3.8-slim-buster

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ app/
COPY config/ config/

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
