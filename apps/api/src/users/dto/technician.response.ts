import { ApiProperty } from '@nestjs/swagger';

/**
 * A technician as the assignment form needs one: who to pick, by name. No
 * email or phone: the form does not need them, and a field in a response is
 * a field somebody will read.
 */
export class Technician {
  id!: string;
  fullName!: string;
}

/**
 * Every technician of the organization. An object with `items` rather than
 * a bare array, the shape of every list in this API: a page cursor can be
 * added later as a field, while a bare array has nowhere to put one without
 * breaking the clients.
 */
export class TechnicianList {
  @ApiProperty({ type: [Technician] })
  items!: Technician[];
}
