import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { collectPublishIssues } from '../server/lib/compliance.mjs';
import { parseWorkMarkdown } from '../server/lib/frontmatter.mjs';
import { isHemodialysisShowcase } from '../src/utils/hemodialysisShowcase.ts';
import { canDownload, needsDisclaimer, workPath } from '../src/utils/works.ts';

const source = readFileSync(new URL('../src/content/works/hemodialysis-management-system.md', import.meta.url), 'utf8');
const { data, body } = parseWorkMarkdown(source);

test('血透系统案例仅在作为已公开的应用作品时获得主打展示', () => {
  assert.equal(isHemodialysisShowcase(data), true);
  assert.equal(isHemodialysisShowcase({ ...data, status: 'draft' }), false);
  assert.equal(isHemodialysisShowcase({ ...data, status: 'hidden' }), false);
  assert.equal(isHemodialysisShowcase({ ...data, category: 'medical' }), false);
  assert.equal(isHemodialysisShowcase({ ...data, placeholder: true }), false);
  assert.equal(workPath(data, 'zh'), '/apps/hemodialysis-management-system/');
  assert.equal(workPath(data, 'en'), '/en/apps/hemodialysis-management-system/');
});

test('血透案例通过发布字段检查且不提供系统入口或下载', () => {
  assert.deepEqual(collectPublishIssues({ ...data, body }), []);
  assert.equal(canDownload(data), false);
  assert.equal(data.fileUrl, undefined);
  assert.equal(needsDisclaimer(data), true);
  assert.match(data.cover, /^\/images\/works\/hemodialysis-management-system\.svg$/);
  const coverBytes = readFileSync(new URL(`../public${data.cover}`, import.meta.url));
  const cover = new TextDecoder('utf-8', { fatal: true }).decode(coverBytes);
  assert.match(cover, /SYNTHETIC DEMO/);
  assert.doesNotMatch(cover, /<(?:image|script|foreignObject)\b|\bhref\s*=/i);
});

test('血透案例的四张实拍均指向站内已发布的 WebP 图片', () => {
  const expected = ['dashboard', 'schedule', 'treatment', 'quality']
    .map((name) => `/images/works/hemodialysis-screens/${name}.webp`);
  assert.deepEqual(data.previewImages, expected);
  for (const path of expected) {
    const bytes = readFileSync(new URL(`../public${path}`, import.meta.url));
    assert.equal(bytes.toString('ascii', 0, 4), 'RIFF');
    assert.equal(bytes.toString('ascii', 8, 12), 'WEBP');
  }
});
