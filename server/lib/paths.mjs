import { resolve, sep } from 'node:path';

export function getProjectRoot() {
  return resolve(process.env.PROJECT_ROOT || process.cwd());
}

export function worksDir(root) {
  return resolve(root, 'src/content/works');
}

export function publicDir(root) {
  return resolve(root, 'public');
}

export function assertInside(root, target) {
  const resolvedRoot = resolve(root);
  const resolvedTarget = resolve(target);
  if (resolvedTarget !== resolvedRoot && !resolvedTarget.startsWith(resolvedRoot + sep)) {
    throw new Error('路径超出允许目录');
  }
  return resolvedTarget;
}

export function assertSlug(slug) {
  if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(slug)) {
    throw new Error('slug 只能使用小写字母、数字和连字符');
  }
  return slug;
}
