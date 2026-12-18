export interface AuthContext {
  userId: string;
  tenantId: string;
  membershipId: string;
  roleKey: string;
  roleName: string;
  permissions: string[];
  sessionId: string;
  isPlatformOwner: boolean;
  requestId: string;
}

export interface AccessTokenPayload {
  sub: string;
  tid: string;
  mid: string;
  sid: string;
  typ: 'access';
}
