
import {
  Injectable,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { PrismaService } from '../../../../libs/infrastructure/src/database/prisma.service';

@Injectable()
export class ProjectsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(userId: string) {
    const memberships = await this.prisma.membership.findMany({
      where: { userId },
      select: { organizationId: true },
    });

    const organizationIds = memberships.map(
      (membership) => membership.organizationId,
    );

    return this.prisma.seoProject.findMany({
      where: {
        organizationId: { in: organizationIds },
        isActive: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findOne(userId: string, projectId: string) {
    const project = await this.prisma.seoProject.findFirst({
      where: {
        id: projectId,
        isActive: true,
        organization: {
          memberships: {
            some: { userId },
          },
        },
      },
    });

    if (!project) {
      throw new NotFoundException('Project not found');
    }

    return project;
  }

  async create(
    userId: string,
    data: { name: string; hostname: string },
  ) {
    const membership = await this.prisma.membership.findFirst({
      where: { userId },
      orderBy: { createdAt: 'asc' },
    });

    if (!membership) {
      throw new NotFoundException('Organization membership not found');
    }

    const name = data.name.trim();
    const hostname = data.hostname
      .trim()
      .toLowerCase()
      .replace(/^https?:\/\//, '')
      .replace(/\/+$/, '');

    if (!name || !hostname) {
      throw new ConflictException('Project name and hostname are required');
    }

    const existing = await this.prisma.seoProject.findUnique({
      where: {
        organizationId_hostname: {
          organizationId: membership.organizationId,
          hostname,
        },
      },
    });

    if (existing) {
      throw new ConflictException(
        'This domain already exists in your organization',
      );
    }

    return this.prisma.seoProject.create({
      data: {
        organizationId: membership.organizationId,
        name,
        hostname,
      },
    });
  }

  async update(
    userId: string,
    projectId: string,
    data: { name?: string; hostname?: string },
  ) {
    await this.findOne(userId, projectId);

    return this.prisma.seoProject.update({
      where: { id: projectId },
      data,
    });
  }

  async remove(userId: string, projectId: string) {
    await this.findOne(userId, projectId);

    return this.prisma.seoProject.update({
      where: { id: projectId },
      data: { isActive: false },
    });
  }
}
