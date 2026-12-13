
import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { ProjectsService } from './projects.service';

@Controller('projects')
@UseGuards(JwtAuthGuard)
export class ProjectsController {
  constructor(
    private readonly projectsService: ProjectsService,
  ) {}

  @Get()
  findAll(@Req() req: { user: { userId: string } }) {
    return this.projectsService.findAll(req.user.userId);
  }

  @Get(':id')
  findOne(
    @Req() req: { user: { userId: string } },
    @Param('id') id: string,
  ) {
    return this.projectsService.findOne(req.user.userId, id);
  }

  @Post()
  create(
    @Req() req: { user: { userId: string } },
    @Body() body: { name: string; hostname: string },
  ) {
    return this.projectsService.create(req.user.userId, body);
  }

  @Patch(':id')
  update(
    @Req() req: { user: { userId: string } },
    @Param('id') id: string,
    @Body() body: { name?: string; hostname?: string },
  ) {
    return this.projectsService.update(
      req.user.userId,
      id,
      body,
    );
  }

  @Delete(':id')
  remove(
    @Req() req: { user: { userId: string } },
    @Param('id') id: string,
  ) {
    return this.projectsService.remove(req.user.userId, id);
  }
}
