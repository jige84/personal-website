import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, extname, resolve } from 'node:path';
import { assertSafeUploadName } from './compliance.mjs';
import { assertInside, assertSlug, publicDir } from './paths.mjs';

const ALLOWED = {
  cover: ['.webp', '.jpg', '.jpeg', '.png'],
  image: ['.webp', '.jpg', '.jpeg', '.png'],
  gallery: ['.webp', '.jpg', '.jpeg', '.png'],
  avatar: ['.webp', '.jpg', '.jpeg', '.png'],
  document: ['.pdf'],
  resume: ['.pdf'],
  video: ['.mp4'],
  app: ['.html'],
};

const LIMITS = {
  cover: 5 * 1024 * 1024,
  image: 8 * 1024 * 1024,
  gallery: 8 * 1024 * 1024,
  avatar: 5 * 1024 * 1024,
  document: 20 * 1024 * 1024,
  resume: 10 * 1024 * 1024,
  video: 50 * 1024 * 1024,
  app: 2 * 1024 * 1024,
};

function safeExt(filename, kind) {
  const ext = extname(filename).toLowerCase();
  if (!ALLOWED[kind]?.includes(ext)) throw new Error(`不支持的文件类型：${ext || '无扩展名'}`);
  return ext;
}

export function resolveUploadTarget(root, { kind, slug, filename, replacePath }) {
  assertSafeUploadName(filename);
  const ext = safeExt(filename, kind);
  if (replacePath) {
    if (!replacePath.startsWith('/') || replacePath.includes('..')) throw new Error('替换路径无效');
    if (extname(replacePath).toLowerCase() === ext) {
      const target = assertInside(publicDir(root), resolve(publicDir(root), `.${replacePath}`));
      return { target, url: replacePath };
    }
  }
  if (kind === 'avatar') return { target: resolve(publicDir(root), `images/profile-renjige${ext}`), url: `/images/profile-renjige${ext}` };
  if (kind === 'resume') return { target: resolve(publicDir(root), 'documents/resume-renjige.pdf'), url: '/documents/resume-renjige.pdf' };
  const safeSlug = assertSlug(slug);
  if (kind === 'cover' || kind === 'image') {
    return { target: resolve(publicDir(root), `images/works/${safeSlug}${ext}`), url: `/images/works/${safeSlug}${ext}` };
  }
  if (kind === 'gallery') {
    const name = `${Date.now()}${ext}`;
    return { target: resolve(publicDir(root), `images/works/${safeSlug}/${name}`), url: `/images/works/${safeSlug}/${name}` };
  }
  if (kind === 'document') {
    return { target: resolve(publicDir(root), `documents/handouts/${safeSlug}.pdf`), url: `/documents/handouts/${safeSlug}.pdf` };
  }
  if (kind === 'video') {
    return { target: resolve(publicDir(root), `videos/${safeSlug}.mp4`), url: `/videos/${safeSlug}.mp4` };
  }
  if (kind === 'app') {
    return { target: resolve(publicDir(root), `apps/${safeSlug}.html`), url: `/apps/${safeSlug}.html` };
  }
  throw new Error('未知上传类型');
}

export function saveUpload(root, file, options) {
  const limit = LIMITS[options.kind];
  if (!limit) throw new Error('未知上传类型');
  if (file.buffer.length > limit) throw new Error('文件超过大小限制');
  const { target, url } = resolveUploadTarget(root, { ...options, filename: file.filename });
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, file.buffer);
  return { url, bytes: file.buffer.length };
}
