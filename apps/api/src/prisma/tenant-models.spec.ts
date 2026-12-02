import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { scopedModelNames } from './tenant-db.js';

/**
 * The tenant list in `tenant-db.ts` against the schema it guards.
 *
 * A model left off that list is not refused: the extension passes it
 * through unfiltered, so every query on it reads all companies, and every
 * test that uses one company at a time stays green. Step 32 nearly shipped
 * `attachments` that way. This reads the schema itself, so a new model with
 * `orgId` fails here the day it is added.
 */

/** Models with `orgId` that are left unscoped on purpose, and why. */
const UNSCOPED_ON_PURPOSE = new Map<string, string>([
  // Listed so the reason travels with the exception. Remove the entry if
  // the model ever loses its `orgId`.
]);

/** Model name and field names, from the schema text. */
function modelsInSchema(): Map<string, string[]> {
  const schema = readFileSync(
    resolve(import.meta.dirname, '..', '..', 'prisma', 'schema.prisma'),
    'utf8',
  );

  const models = new Map<string, string[]>();

  for (const [, name = '', body = ''] of schema.matchAll(/^model (\w+) \{([\s\S]*?)^\}/gm)) {
    const fields = body
      .split('\n')
      .map((line) => line.trim())
      .filter((line) => /^\w/.test(line))
      .map((line) => line.split(/\s+/)[0] ?? '');
    models.set(name, fields);
  }

  return models;
}

describe('tenant model list', () => {
  const models = modelsInSchema();

  it('reads the schema at all', () => {
    // A regex that matched nothing would make the test below pass on an
    // empty list. Two models every version of this schema has.
    expect(models.get('Organization')).toContain('id');
    expect(models.get('User')).toContain('orgId');
  });

  it('scopes every model that has orgId, unless it says why not', () => {
    const withOrgId = [...models]
      .filter(([, fields]) => fields.includes('orgId'))
      .map(([name]) => name)
      .filter((name) => !UNSCOPED_ON_PURPOSE.has(name));

    const scoped = new Set(scopedModelNames());

    expect(withOrgId.filter((name) => !scoped.has(name))).toEqual([]);
  });

  it('names only models that exist', () => {
    // A renamed model would leave its old name here, scoping nothing.
    expect(scopedModelNames().filter((name) => !models.has(name))).toEqual([]);
  });
});
