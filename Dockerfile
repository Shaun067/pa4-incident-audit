FROM python:3.12-slim
LABEL org.bytown.seed=$SEED
ARG SEED=11
LABEL org.bytown.course=NET2008
WORKDIR /app
COPY linkwatch.py server.py ./
COPY data/ ./data/
EXPOSE 8811
CMD ["python", "server.py"]
