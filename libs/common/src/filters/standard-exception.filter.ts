import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus } from '@nestjs/common';
import { randomUUID } from 'crypto';

@Catch()
export class StandardExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse();
    const request = ctx.getRequest();
    const requestId = request.headers['x-request-id'] ?? randomUUID();

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let code = 'INTERNAL_ERROR';
    let message = 'An unexpected error occurred';
    let details: unknown[] = [];

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      const body = exception.getResponse();
      if (typeof body === 'string') {
        message = body;
      } else if (typeof body === 'object') {
        const payload = body as { message?: unknown; error?: unknown };
        message = Array.isArray(payload.message) ? 'Validation failed' : String(payload.message ?? exception.message);
        details = Array.isArray(payload.message) ? payload.message : [];
      }
      code = this.codeForStatus(status);
    }

    response.status(status).setHeader('x-request-id', requestId).json({
      success: false,
      error: { code, message, details },
      request_id: requestId,
    });
  }

  private codeForStatus(status: number): string {
    const codes: Record<number, string> = {
      400: 'BAD_REQUEST',
      401: 'UNAUTHORIZED',
      403: 'FORBIDDEN',
      404: 'NOT_FOUND',
      409: 'CONFLICT',
      429: 'RATE_LIMITED',
    };
    return codes[status] ?? (status >= 500 ? 'INTERNAL_ERROR' : 'HTTP_ERROR');
  }
}
