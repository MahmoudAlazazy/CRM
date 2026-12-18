import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService, TenantTx } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { AddTeamMemberDto, CreateTeamDto, UpdateTeamDto } from './dto/team.dto';

/**
 * Sales teams: who is grouped with whom, and who leads them. A team is a
 * grouping only — removing someone from a team never touches their membership
 * in the company, and deleting a team leaves every member in place.
 */
@Injectable()
export class TeamsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async list(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const teams = await tx.team.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        orderBy: { createdAt: 'asc' },
        include: {
          manager: { include: { user: { select: { fullName: true, email: true } } } },
          members: { include: { membership: { include: { user: { select: { fullName: true, email: true } }, role: true } } } },
        },
      });
      return teams.map((team) => this.serialize(team));
    });
  }

  async get(ctx: AuthContext, teamId: string) {
    return this.tenant.run(ctx.tenantId, (tx) => this.loadTeam(tx, ctx, teamId));
  }

  /** The same read, inside a transaction that has not committed yet. */
  private async loadTeam(tx: TenantTx, ctx: AuthContext, teamId: string) {
    const team = await tx.team.findFirst({
      where: { id: teamId, tenantId: ctx.tenantId, deletedAt: null },
      include: {
        manager: { include: { user: { select: { fullName: true, email: true } } } },
        members: {
          include: {
            membership: {
              include: { user: { select: { fullName: true, email: true } }, role: true },
            },
          },
        },
      },
    });
    if (!team) throw AppError.notFound('الفريق غير موجود.');
    return this.serialize(team);
  }

  async create(ctx: AuthContext, dto: CreateTeamDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      if (dto.managerMembershipId) await this.assertMember(tx, ctx, dto.managerMembershipId);
      const clash = await tx.team.findFirst({
        where: { tenantId: ctx.tenantId, name: dto.name, deletedAt: null },
        select: { id: true },
      });
      if (clash) throw AppError.conflict('فيه فريق بنفس الاسم.');
      const team = await tx.team.create({
        data: {
          tenantId: ctx.tenantId,
          name: dto.name,
          managerMembershipId: dto.managerMembershipId ?? null,
          createdBy: ctx.membershipId,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'team.create',
        entityType: 'team',
        entityId: team.id,
        after: { name: team.name },
      });
      return this.loadTeam(tx, ctx, team.id);
    });
  }

  async update(ctx: AuthContext, teamId: string, dto: UpdateTeamDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const team = await tx.team.findFirst({
        where: { id: teamId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!team) throw AppError.notFound('الفريق غير موجود.');
      if (dto.managerMembershipId) await this.assertMember(tx, ctx, dto.managerMembershipId);
      await tx.team.update({
        where: { id: team.id },
        data: {
          ...(dto.name !== undefined ? { name: dto.name } : {}),
          ...(dto.managerMembershipId !== undefined
            ? { managerMembershipId: dto.managerMembershipId }
            : {}),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'team.update',
        entityType: 'team',
        entityId: team.id,
        before: { name: team.name, managerMembershipId: team.managerMembershipId },
        after: { name: dto.name ?? team.name, managerMembershipId: dto.managerMembershipId ?? team.managerMembershipId },
      });
      return this.loadTeam(tx, ctx, team.id);
    });
  }

  async remove(ctx: AuthContext, teamId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const team = await tx.team.findFirst({
        where: { id: teamId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!team) throw AppError.notFound('الفريق غير موجود.');
      // Soft delete, and the membership rows go with it — the people stay.
      await tx.teamMember.deleteMany({ where: { teamId: team.id } });
      await tx.team.update({ where: { id: team.id }, data: { deletedAt: new Date() } });
      await this.audit.record(tx, ctx, {
        action: 'team.delete',
        entityType: 'team',
        entityId: team.id,
        before: { name: team.name },
      });
      return { id: team.id, deleted: true };
    });
  }

  async addMember(ctx: AuthContext, teamId: string, dto: AddTeamMemberDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const team = await tx.team.findFirst({
        where: { id: teamId, tenantId: ctx.tenantId, deletedAt: null },
        select: { id: true },
      });
      if (!team) throw AppError.notFound('الفريق غير موجود.');
      await this.assertMember(tx, ctx, dto.membershipId);
      await tx.teamMember.upsert({
        where: { teamId_membershipId: { teamId: team.id, membershipId: dto.membershipId } },
        create: { teamId: team.id, tenantId: ctx.tenantId, membershipId: dto.membershipId },
        update: {},
      });
      await this.audit.record(tx, ctx, {
        action: 'team.member_add',
        entityType: 'team',
        entityId: team.id,
        after: { membershipId: dto.membershipId },
      });
      return this.loadTeam(tx, ctx, team.id);
    });
  }

  async removeMember(ctx: AuthContext, teamId: string, membershipId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const team = await tx.team.findFirst({
        where: { id: teamId, tenantId: ctx.tenantId, deletedAt: null },
        select: { id: true, managerMembershipId: true },
      });
      if (!team) throw AppError.notFound('الفريق غير موجود.');
      await tx.teamMember.deleteMany({ where: { teamId: team.id, membershipId } });
      if (team.managerMembershipId === membershipId) {
        await tx.team.update({ where: { id: team.id }, data: { managerMembershipId: null } });
      }
      await this.audit.record(tx, ctx, {
        action: 'team.member_remove',
        entityType: 'team',
        entityId: team.id,
        before: { membershipId },
      });
      return this.loadTeam(tx, ctx, team.id);
    });
  }

  private async assertMember(tx: TenantTx, ctx: AuthContext, membershipId: string) {
    const membership = await tx.membership.findFirst({
      where: { id: membershipId, tenantId: ctx.tenantId, status: 'active' },
      select: { id: true },
    });
    if (!membership) {
      throw AppError.validation([{ field: 'membershipId', code: 'unknown' }], 'الموظف غير موجود في الشركة.');
    }
  }

  private serialize(team: {
    id: string;
    name: string;
    managerMembershipId: string | null;
    manager?: { id: string; user: { fullName: string; email: string } } | null;
    members?: Array<{
      membershipId: string;
      membership: { id: string; jobTitle: string | null; user: { fullName: string; email: string }; role: { key: string; name: string } };
    }>;
    createdAt: Date;
  }) {
    return {
      id: team.id,
      name: team.name,
      managerMembershipId: team.managerMembershipId,
      managerName: team.manager?.user.fullName ?? team.manager?.user.email ?? null,
      memberCount: team.members?.length ?? 0,
      members: (team.members ?? []).map((row) => ({
        membershipId: row.membershipId,
        name: row.membership.user.fullName,
        email: row.membership.user.email,
        role: { key: row.membership.role.key, name: row.membership.role.name },
        jobTitle: row.membership.jobTitle,
        isManager: row.membershipId === team.managerMembershipId,
      })),
      createdAt: team.createdAt,
    };
  }
}
