import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

@ApiTags('System')
@Controller('health')
export class HealthController {
  @Get()
  @ApiOkResponse({ description: 'Service health and dependencies' })
  health() {
    return {
      success: true,
      data: {
        status: 'ok',
        service: 'seo-intelligence-engine',
        timestamp: new Date().toISOString(),
      },
    };
  }
}
