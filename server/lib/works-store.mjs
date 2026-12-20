import { existsSync, readdirSync, readFileSync, unlinkSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { collectPublishIssues } from './compliance.mjs';
import { parseWorkMarkdown, stringifyWorkMarkdown } from './frontmatter.mjs';
import { assertInside, assertSlug, worksDir } from './paths.mjs';
import { normalizeVideoFields } from './video.mjs';

const REQUIRED_DEFAULTS = {
  kind: 'resource',
  featured: false,
  status: 'draft',
  aiGenerated: false,
  audience: 'professional',
  allowDownload: false,
  placeholder: false,
};

function workPath(root, slug) {
  return assertInside(worksDir(root), resolve(worksDir(root), `${assertSlug(slug)}.md`));
}

export function listWorks(root) {
  return readdirSync(worksDir(root))
    .filter((name) => name.endsWith('.md'))
    .map((name) => readWork(root, name.replace(/\.md$/, '')))
    .sort((a, b) => String(b.publishedAt).localeCompare(String(a.publishedAt)));
}

export function readWork(root, slug) {
  const file = workPath(root, slug);
  if (!existsSync(file)) throw new Error('作品不存在');
  const parsed = parseWorkMarkdown(readFileSync(file, 'utf8'));
  return { ...parsed.data, slug: parsed.data.slug || slug, body: parsed.body };
}

function normalizeWork(input, slug) {
  const tags = Array.isArray(input.tags)
    ? input.tags
    : String(input.tags || '')
        .split(/[,，]/)
        .map((item) => item.trim())
        .filter(Boolean);
  const previewImages = Array.isArray(input.previewImages)
    ? input.previewImages.filter(Boolean)
    : String(input.previewImages || '')
        .split(/\r?\n/)
        .map((item) => item.trim())
        .filter(Boolean);
  const techStack = Array.isArray(input.techStack)
    ? input.techStack.filter(Boolean)
    : String(input.techStack || '')
        .split(/[,，]/)
        .map((item) => item.trim())
        .filter(Boolean);
  return {
    ...REQUIRED_DEFAULTS,
    ...input,
    slug,
    year: Number(input.year) || new Date().getFullYear(),
    featured: Boolean(input.featured),
    aiGenerated: Boolean(input.aiGenerated),
    allowDownload: Boolean(input.allowDownload),
    medicalScene: Boolean(input.medicalScene),
    placeholder: Boolean(input.placeholder),
    tags,
    previewImages,
    techStack,
    body: String(input.body || ''),
    ...normalizeVideoFields(input),
  };
}

export function saveWork(root, input, { creating = false } = {}) {
  const slug = assertSlug(String(input.slug || ''));
  const file = workPath(root, slug);
  if (creating && existsSync(file)) throw new Error('slug 已存在');
  if (!creating && !existsSync(file)) throw new Error('作品不存在');
  const work = normalizeWork(input, slug);
  if (work.status === 'published') {
    if (!input.complianceConfirmed) throw new Error('发布前须确认已完成 C1–C7 核对');
    const issues = collectPublishIssues(work);
    if (issues.length) throw new Error(issues.join('；'));
  }
  const markdown = stringifyWorkMarkdown(work, work.body);
  writeFileSync(file, markdown, 'utf8');
  return readWork(root, slug);
}

export function deleteWork(root, slug) {
  const file = workPath(root, slug);
  if (!existsSync(file)) throw new Error('作品不存在');
  unlinkSync(file);
}
