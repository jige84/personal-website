import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { readFileSync, existsSync } from 'node:fs';
import { extname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { clearSession, createSession, loginAllowed, passwordsMatch, readSession, recordLoginFailure } from './lib/auth.mjs';
import { ensureAdminPassword, loadEnvFile } from './lib/env.mjs';
import { parseMultipart } from './lib/multipart.mjs';
import { getProjectRoot } from './lib/paths.mjs';
import { readSiteConfig, updateSiteConfig } from './lib/site-store.mjs';
import { saveUpload } from './lib/upload.mjs';
import { deleteWork, listWorks, readWork, saveWork } from './lib/works-store.mjs';

const ROOT = getProjectRoot();
loadEnvFile(ROOT);
const passwordState = process.env.ADMIN_SKIP_ENV === '1' ? { generated: false } : ensureAdminPassword(ROOT);
const HOST = process.env.ADMIN_HOST || '127.0.0.1';
const PORT = Number(process.env.ADMIN_PORT || 4322);
const MAX_BODY = 60 * 1024 * 1024;
const ADMIN_DIR = resolve(fileURLToPath(new URL('../admin', import.meta.url)));

function send(res, status, body, headers = {}) {
  const payload = typeof body === 'string' || Buffer.isBuffer(body) ? body : JSON.stringify(body);
  res.writeHead(status, {
    'Content-Type': typeof body === 'string' || Buffer.isBuffer(body) ? headers['Content-Type'] || 'text/plain; charset=utf-8' : 'application/json; charset=utf-8',
    ...headers,
  });
  res.end(payload);
}

function readBody(req) {
  return new Promise((resolveBody, reject) => {
    const chunks = [];
    let size = 0;
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY) {
        reject(new Error('请求体过大'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => resolveBody(Buffer.concat(chunks)));
    req.on('error', reject);
  });
}

function requireAuth(req, res) {
  if (readSession(req.headers.cookie)) return true;
  send(res, 401, { error: '请先登录' });
  return false;
}

function serveAdminAsset(res, urlPath) {
  const relative = urlPath === '/' ? 'index.html' : urlPath.replace(/^\//, '');
  const file = resolve(ADMIN_DIR, relative);
  if (!file.startsWith(ADMIN_DIR) || !existsSync(file)) {
    send(res, 404, 'Not Found');
    return;
  }
  const types = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8' };
  send(res, 200, readFileSync(file), { 'Content-Type': types[extname(file)] || 'application/octet-stream' });
}

async function rebuildSite() {
  if (process.env.ADMIN_SKIP_BUILD === '1') return { skipped: true };
  await new Promise((resolveBuild, reject) => {
    const child = spawn(process.platform === 'win32' ? 'npm.cmd' : 'npm', ['run', 'build'], {
      cwd: ROOT,
      stdio: 'inherit',
      shell: process.platform === 'win32',
    });
    child.on('exit', (code) => (code === 0 ? resolveBuild() : reject(new Error(`构建失败，退出码 ${code}`))));
  });
  return { skipped: false };
}

async function handleApi(req, res, url) {
  if (url.pathname === '/api/login' && req.method === 'POST') {
    if (!loginAllowed()) return send(res, 429, { error: '登录失败次数过多，请稍后再试' });
    const body = JSON.parse((await readBody(req)).toString('utf8') || '{}');
    if (!passwordsMatch(body.password, process.env.ADMIN_PASSWORD)) {
      recordLoginFailure();
      return send(res, 401, { error: '密码不正确' });
    }
    const token = createSession();
    return send(res, 200, { ok: true }, { 'Set-Cookie': `admin_session=${token}; HttpOnly; SameSite=Strict; Path=/` });
  }
  if (url.pathname === '/api/logout' && req.method === 'POST') {
    clearSession(req.headers.cookie);
    return send(res, 200, { ok: true }, { 'Set-Cookie': 'admin_session=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0' });
  }
  if (url.pathname === '/api/session' && req.method === 'GET') {
    return send(res, 200, { authenticated: readSession(req.headers.cookie) });
  }
  if (!requireAuth(req, res)) return;

  if (url.pathname === '/api/works' && req.method === 'GET') {
    const q = (url.searchParams.get('q') || '').trim();
    const category = url.searchParams.get('category') || '';
    const status = url.searchParams.get('status') || '';
    const dialysisOnly = url.searchParams.get('dialysis') === '1';
    const works = listWorks(ROOT).filter((work) => {
      if (category && work.category !== category) return false;
      if (status && work.status !== status) return false;
      if (dialysisOnly && !(work.tags || []).some((tag) => /透析|血液净化|CRRT/.test(String(tag)))) return false;
      if (!q) return true;
      return [work.title, work.slug, ...(work.tags || [])].join(' ').includes(q);
    });
    return send(res, 200, { works });
  }

  const workMatch = url.pathname.match(/^\/api\/works\/([a-z0-9-]+)$/);
  if (workMatch && req.method === 'GET') return send(res, 200, { work: readWork(ROOT, workMatch[1]) });
  if (url.pathname === '/api/works' && req.method === 'POST') {
    const body = JSON.parse((await readBody(req)).toString('utf8') || '{}');
    const work = saveWork(ROOT, body, { creating: true });
    if (body.rebuild) await rebuildSite();
    return send(res, 200, { work });
  }
  if (workMatch && req.method === 'PUT') {
    const body = JSON.parse((await readBody(req)).toString('utf8') || '{}');
    const work = saveWork(ROOT, { ...body, slug: workMatch[1] }, { creating: false });
    if (body.rebuild) await rebuildSite();
    return send(res, 200, { work });
  }
  if (workMatch && req.method === 'DELETE') {
    deleteWork(ROOT, workMatch[1]);
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/api/upload' && req.method === 'POST') {
    const parsed = parseMultipart(await readBody(req), req.headers['content-type']);
    const file = parsed.files.file;
    if (!file) throw new Error('缺少上传文件');
    const saved = saveUpload(ROOT, file, {
      kind: parsed.fields.kind,
      slug: parsed.fields.slug,
      replacePath: parsed.fields.replacePath || '',
    });
    return send(res, 200, saved);
  }
  if (url.pathname === '/api/site' && req.method === 'GET') return send(res, 200, { site: readSiteConfig(ROOT) });
  if (url.pathname === '/api/site' && req.method === 'PUT') {
    const body = JSON.parse((await readBody(req)).toString('utf8') || '{}');
    const site = updateSiteConfig(ROOT, body);
    if (body.rebuild) await rebuildSite();
    return send(res, 200, { site });
  }
  if (url.pathname === '/api/rebuild' && req.method === 'POST') {
    return send(res, 200, await rebuildSite());
  }
  send(res, 404, { error: '接口不存在' });
}

const server = createServer(async (req, res) => {
  try {
    const url = new URL(req.url || '/', `http://${HOST}:${PORT}`);
    if (url.pathname.startsWith('/api/')) return await handleApi(req, res, url);
    if (req.method === 'GET') return serveAdminAsset(res, url.pathname);
    send(res, 405, { error: '方法不允许' });
  } catch (error) {
    send(res, 400, { error: error instanceof Error ? error.message : '请求失败' });
  }
});

server.listen(PORT, HOST, () => {
  console.log(`内容管理端: http://${HOST}:${PORT}/`);
  if (passwordState.generated) console.log(`已生成本地管理密码，并写入 .env：${passwordState.password}`);
});
