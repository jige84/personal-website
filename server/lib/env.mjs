import { randomBytes } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

export function loadEnvFile(root) {
  const envPath = resolve(root, '.env');
  if (!existsSync(envPath)) return;
  const text = readFileSync(envPath, 'utf8');
  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq <= 0) continue;
    const key = line.slice(0, eq).trim();
    const value = line.slice(eq + 1).trim().replace(/^['"]|['"]$/g, '');
    if (!(key in process.env)) process.env[key] = value;
  }
}

export function ensureAdminPassword(root) {
  if (process.env.ADMIN_PASSWORD) return { generated: false, password: process.env.ADMIN_PASSWORD };
  const password = randomBytes(9).toString('base64url');
  const envPath = resolve(root, '.env');
  const existing = existsSync(envPath) ? readFileSync(envPath, 'utf8') : '';
  const next = `${existing}${existing && !existing.endsWith('\n') ? '\n' : ''}ADMIN_PASSWORD=${password}\n`;
  writeFileSync(envPath, next, 'utf8');
  process.env.ADMIN_PASSWORD = password;
  return { generated: true, password };
}
