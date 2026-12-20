import { randomBytes, timingSafeEqual } from 'node:crypto';

const sessions = new Map();
const failures = [];
const SESSION_MS = 8 * 60 * 60 * 1000;
const WINDOW_MS = 15 * 60 * 1000;
const MAX_FAILURES = 5;

function pruneFailures(now) {
  while (failures.length && now - failures[0] > WINDOW_MS) failures.shift();
}

export function loginAllowed() {
  pruneFailures(Date.now());
  return failures.length < MAX_FAILURES;
}

export function recordLoginFailure() {
  failures.push(Date.now());
}

export function passwordsMatch(input, expected) {
  const left = Buffer.from(String(input || ''));
  const right = Buffer.from(String(expected || ''));
  if (left.length !== right.length) return false;
  return timingSafeEqual(left, right);
}

export function createSession() {
  const token = randomBytes(24).toString('hex');
  sessions.set(token, Date.now() + SESSION_MS);
  return token;
}

export function readSession(cookieHeader) {
  const match = /(?:^|;\s*)admin_session=([a-f0-9]+)/.exec(cookieHeader || '');
  if (!match) return false;
  const expires = sessions.get(match[1]);
  if (!expires || expires < Date.now()) {
    sessions.delete(match[1]);
    return false;
  }
  return true;
}

export function clearSession(cookieHeader) {
  const match = /(?:^|;\s*)admin_session=([a-f0-9]+)/.exec(cookieHeader || '');
  if (match) sessions.delete(match[1]);
}
