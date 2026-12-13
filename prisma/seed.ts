import { PrismaClient, RoleName } from '@prisma/client';

const prisma = new PrismaClient();

const permissions = [
  'projects.read',
  'projects.write',
  'crawls.run',
  'audits.run',
  'keywords.read',
  'keywords.write',
  'content.write',
  'content.approve',
  'content.publish',
  'recommendations.approve',
  'integrations.manage',
  'analytics.read',
  'tasks.manage',
];

const rolePermissions: Record<RoleName, string[]> = {
  ADMIN: permissions,
  SEO_MANAGER: [
    'projects.read',
    'projects.write',
    'crawls.run',
    'audits.run',
    'keywords.read',
    'keywords.write',
    'content.write',
    'content.approve',
    'recommendations.approve',
    'integrations.manage',
    'analytics.read',
    'tasks.manage',
  ],
  CONTENT_EDITOR: ['projects.read', 'content.write', 'tasks.manage', 'analytics.read'],
  ANALYST: [
    'projects.read',
    'keywords.read',
    'keywords.write',
    'audits.run',
    'analytics.read',
    'tasks.manage',
  ],
  VIEWER: ['projects.read', 'analytics.read', 'keywords.read'],
};

async function main(): Promise<void> {
  for (const key of permissions) {
    await prisma.permission.upsert({
      where: { key },
      update: {},
      create: {
        key,
        description: `Permission for ${key}`,
      },
    });
  }

  for (const roleName of Object.keys(rolePermissions) as RoleName[]) {
    await prisma.role.upsert({
      where: { name: roleName },
      update: {},
      create: {
        name: roleName,
        description: `${roleName} role`,
      },
    });
  }

  for (const roleName of Object.keys(rolePermissions) as RoleName[]) {
    const role = await prisma.role.findUniqueOrThrow({ where: { name: roleName } });
    for (const key of rolePermissions[roleName]) {
      const permission = await prisma.permission.findUniqueOrThrow({ where: { key } });
      await prisma.rolePermission.upsert({
        where: { roleId_permissionId: { roleId: role.id, permissionId: permission.id } },
        update: {},
        create: { roleId: role.id, permissionId: permission.id },
      });
    }
  }

  await prisma.auditRule.upsert({
    where: { ruleKey_ruleVersion: { ruleKey: 'TITLE_LENGTH', ruleVersion: '1.0.0' } },
    update: { isActive: true },
    create: {
      ruleKey: 'TITLE_LENGTH',
      ruleVersion: '1.0.0',
      title: 'Title length',
      description: 'Title should contain between 30 and 60 characters.',
      severity: 'WARNING',
      category: 'ONPAGE',
      config: { minCharacters: 30, maxCharacters: 60 },
    },
  });

  await prisma.auditRule.upsert({
    where: { ruleKey_ruleVersion: { ruleKey: 'META_DESCRIPTION_LENGTH', ruleVersion: '1.0.0' } },
    update: { isActive: true },
    create: {
      ruleKey: 'META_DESCRIPTION_LENGTH',
      ruleVersion: '1.0.0',
      title: 'Meta description length',
      description: 'Meta description should contain between 120 and 160 characters.',
      severity: 'WARNING',
      category: 'ONPAGE',
      config: { minCharacters: 120, maxCharacters: 160 },
    },
  });

  await prisma.auditRule.upsert({
    where: { ruleKey_ruleVersion: { ruleKey: 'CANONICAL_PRESENT', ruleVersion: '1.0.0' } },
    update: { isActive: true },
    create: {
      ruleKey: 'CANONICAL_PRESENT',
      ruleVersion: '1.0.0',
      title: 'Canonical URL present',
      description: 'Canonical URLs help prevent duplicate-content ambiguity.',
      severity: 'INFO',
      category: 'TECHNICAL',
      config: { requireCanonical: true },
    },
  });

  await prisma.scoringRubric.upsert({
    where: { name_version: { name: 'seo-content-default', version: '1.0.0' } },
    update: { isActive: true },
    create: {
      name: 'seo-content-default',
      version: '1.0.0',
      factors: [
        { key: 'keyword_coverage', weight: 0.25 },
        { key: 'search_intent', weight: 0.20 },
        { key: 'readability', weight: 0.15 },
        { key: 'structure', weight: 0.15 },
        { key: 'topical_depth', weight: 0.15 },
        { key: 'internal_links', weight: 0.10 },
      ],
    },
  });

  await prisma.promptVersion.upsert({
    where: { key_version: { key: 'content-brief', version: '1.0.0' } },
    update: { isActive: true },
    create: {
      key: 'content-brief',
      version: '1.0.0',
      templateText: 'Create an evidence-backed SEO brief for target keyword: {{keyword}}.',
      modelTarget: 'provider-model-independent',
    },
  });

  await prisma.promptVersion.upsert({
    where: { key_version: { key: 'content-draft', version: '1.0.0' } },
    update: { isActive: true },
    create: {
      key: 'content-draft',
      version: '1.0.0',
      templateText: 'Draft the approved content brief while preserving factual provenance.',
      modelTarget: 'provider-model-independent',
    },
  });

  const organization = await prisma.organization.upsert({
    where: { slug: 'demo-seo-agency' },
    update: {},
    create: { name: 'Demo SEO Agency', slug: 'demo-seo-agency' },
  });

  const adminRole = await prisma.role.findUniqueOrThrow({ where: { name: 'ADMIN' } });
  const user = await prisma.user.upsert({
    where: { email: 'admin@example.com' },
    update: {},
    create: {
      email: 'admin@example.com',
      passwordHash: '$seed-change-this-before-production$',
      displayName: 'Local Administrator',
    },
  });

  await prisma.membership.upsert({
    where: { organizationId_userId: { organizationId: organization.id, userId: user.id } },
    update: { roleId: adminRole.id },
    create: { organizationId: organization.id, userId: user.id, roleId: adminRole.id },
  });

  await prisma.seoProject.upsert({
    where: {
      organizationId_hostname: {
        organizationId: organization.id,
        hostname: 'example.com',
      },
    },
    update: {},
    create: {
      organizationId: organization.id,
      name: 'Example.com SEO Intelligence',
      hostname: 'example.com',
    },
  });

  const project = await prisma.seoProject.findUniqueOrThrow({
    where: {
      organizationId_hostname: {
        organizationId: organization.id,
        hostname: 'example.com',
      },
    },
  });

  await prisma.projectSettings.upsert({
    where: { seoProjectId: project.id },
    update: {},
    create: {
      organizationId: organization.id,
      seoProjectId: project.id,
      timezone: 'UTC',
      locale: 'en-US',
      settings: { mockMode: true, rateLimitEnabled: true },
    },
  });

  await prisma.crawlConfig.upsert({
    where: { id: '00000000-0000-0000-0000-000000000001' },
    update: {},
    create: {
      id: '00000000-0000-0000-0000-000000000001',
      organizationId: organization.id,
      seoProjectId: project.id,
      scopeMode: 'HOST',
      maxDepth: 3,
      maxPages: 1000,
      concurrency: 4,
      timeoutMs: 15000,
      rateLimitRps: 2,
      respectRobots: true,
      redirectCap: 5,
      allowlist: ['https://example.com/**'],
      exclusions: ['/wp-admin/**'],
    },
  });

  console.log(`Seeded organization ${organization.slug} and project ${project.hostname}`);
}

main()
  .catch((error: unknown) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
