import type { AuthenticatedUser } from '../auth/authenticated-request.js';
import type { Prisma } from '../generated/prisma/client.js';

/**
 * Which of the organization's requests a caller may see, as a `where`
 * fragment. Decided with the owner 30.11.2026.
 *
 * A resident sees the requests they filed: the project document gives them
 * "their own requests", and a neighbour's leak is the neighbour's business.
 * A technician sees what is assigned to them and what they filed themselves
 * -- the light they reported on the stairs on their way to another job. A
 * manager sees all of them. The organization is the tenant extension's job.
 */
export function visibleRequests(user: AuthenticatedUser): Prisma.RequestWhereInput {
  switch (user.role) {
    case 'manager':
      return {};
    case 'technician':
      return { OR: [{ assignedToId: user.id }, { createdById: user.id }] };
    case 'resident':
      return { createdById: user.id };
  }
}
