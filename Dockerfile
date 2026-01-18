FROM python:3.9-slim
RUN pip install flask -i https://pypi.tuna.tsinghua.edu.cn/simple
COPY app.py .
EXPOSE 5000
CMD ["python", "app.py"]
