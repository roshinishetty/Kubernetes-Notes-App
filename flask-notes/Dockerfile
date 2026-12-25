FROM python:3.12-slim
WORKDIR /app

RUN pip3 install flask

COPY . .
EXPOSE 5000
CMD ["python", "app.py"]


