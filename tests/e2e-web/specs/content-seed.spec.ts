// Stage 2 — all five copies of the demo data are identical and on the expected version,
// so the site, portal and both apps show the same content.
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { expect, test } from '@playwright/test';

const ROOT = resolve(__dirname, '..', '..', '..');
const COPIES = [
  'shared/mock/seed.json',
  'apps/public_web/mock/seed.json',
  'apps/admin_web/mock/seed.json',
  'apps/resident_app/assets/mock/seed.json',
  'apps/inspector_app/assets/mock/seed.json',
];
const EXPECTED_VERSION = process.env.SEED_VERSION || '1.8.3';

test('seed copies are identical and on the expected version', () => {
  const src = process.env.SITE_SRC ? resolve(process.env.SITE_SRC) : ROOT;
  const digests = COPIES.map((p) => {
    const raw = readFileSync(resolve(src, p));
    return { p, sha: createHash('sha1').update(raw).digest('hex').slice(0, 12), version: JSON.parse(raw.toString('utf8')).version };
  });
  const summary = digests.map((d) => `${d.sha} v${d.version} ${d.p}`).join('\n');
  expect(new Set(digests.map((d) => d.sha)).size, `copies differ:\n${summary}`).toBe(1);
  expect(digests[0].version, `seed version:\n${summary}`).toBe(EXPECTED_VERSION);
});

// The demo "today" is 14.12.2026 (the date of the accessibility statements). The log may not
// describe an action before its object existed, or after that day.
test('audit log dates are after the filing date of their object and not later than the demo today', () => {
  const src = process.env.SITE_SRC ? resolve(process.env.SITE_SRC) : ROOT;
  const seed = JSON.parse(readFileSync(resolve(src, 'shared/mock/seed.json'), 'utf8'));
  const lists: Record<string, Array<{ id: string; createdAt?: string; submittedAt?: string }>> = {
    petition: seed.petitions,
    complaint: seed.complaints,
    enforcement: seed.enforcement,
  };
  const demoToday = Date.parse('2026-12-14T23:59:59Z');
  expect(seed.auditLog.length).toBeGreaterThan(0);
  for (const entry of seed.auditLog) {
    const object = lists[entry.entityType]?.find((item) => item.id === entry.entityId);
    expect(object, `${entry.id}: object ${entry.entityType} ${entry.entityId} exists`).toBeTruthy();
    const filed = Date.parse(object!.createdAt ?? object!.submittedAt ?? '');
    const at = Date.parse(entry.at);
    expect(at, `${entry.id} is after the filing of ${entry.entityId}`).toBeGreaterThan(filed);
    expect(at, `${entry.id} is not later than the demo today`).toBeLessThanOrEqual(demoToday);
  }
});
