# API Documentation

The REST API is served under `/api/v1/*`. Swagger UI is available at `/docs`, and service health
is available at `/health`.

Asynchronous operations return `202 Accepted` with a job ID.

Errors use:

```json
{
  "success": false,
  "error": {
    "code": "NOT_FOUND",
    "message": "Resource not found",
    "details": []
  },
  "request_id": "uuid"
}
```
