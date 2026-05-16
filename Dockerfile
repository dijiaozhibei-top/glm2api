FROM python:3.14-slim AS builder

WORKDIR /app
COPY pyproject.toml README.md .
COPY src/ ./src/
RUN pip install --no-cache-dir .

FROM python:3.14-slim
WORKDIR /app
COPY --from=builder /usr/local/lib/python3.14/site-packages /usr/local/lib/python3.14/site-packages
COPY --from=builder /usr/local/bin/glm2api /usr/local/bin/glm2api
COPY .env.example /app/.env.example

EXPOSE 8000
ENV HOST=0.0.0.0 PORT=8000
CMD ["glm2api"]
