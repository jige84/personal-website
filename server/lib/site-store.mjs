import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

function replaceExportString(source, key, value) {
  const pattern = new RegExp(`(${key}:\\s*)'[^']*'`);
  if (!pattern.test(source)) throw new Error(`站点配置缺少字段 ${key}`);
  return source.replace(pattern, `$1'${String(value).replace(/'/g, "\\'")}'`);
}

export function readSiteConfig(root) {
  const text = readFileSync(resolve(root, 'src/config/site.ts'), 'utf8');
  const pick = (key) => {
    const match = text.match(new RegExp(`${key}:\\s*'([^']*)'`));
    return match ? match[1] : '';
  };
  return {
    name: pick('name'),
    email: pick('email'),
    github: pick('github'),
    photo: pick('photo'),
    resumePdf: pick('resumePdf'),
  };
}

export function updateSiteConfig(root, patch) {
  const sitePath = resolve(root, 'src/config/site.ts');
  const resumePath = resolve(root, 'src/config/resume.ts');
  let site = readFileSync(sitePath, 'utf8');
  let resume = readFileSync(resumePath, 'utf8');
  for (const key of ['email', 'github', 'photo', 'resumePdf']) {
    if (patch[key] !== undefined) site = replaceExportString(site, key, patch[key]);
  }
  if (patch.photo !== undefined) resume = replaceExportString(resume, 'photo', patch.photo);
  writeFileSync(sitePath, site, 'utf8');
  writeFileSync(resumePath, resume, 'utf8');
  return readSiteConfig(root);
}
