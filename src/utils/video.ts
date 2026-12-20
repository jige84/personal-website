/** B 站 BV 号：BV 加 10 位字母或数字。 */
const BV_PATTERN = /^BV[0-9A-Za-z]{10}$/;
const BV_IN_TEXT = /BV[0-9A-Za-z]{10}/;

export const BILIBILI_PLAYER_BASE = 'https://player.bilibili.com/player.html';

function hostMatches(hostname: string, root: string): boolean {
  return hostname === root || hostname.endsWith(`.${root}`);
}

export function extractBilibiliBv(raw?: string | null): string {
  const text = String(raw ?? '').trim();
  if (!text) return '';
  if (BV_PATTERN.test(text)) return text;
  const match = text.match(BV_IN_TEXT);
  return match && BV_PATTERN.test(match[0]) ? match[0] : '';
}

export function bilibiliEmbedUrl(bv: string, playerBase = BILIBILI_PLAYER_BASE): string {
  const normalized = extractBilibiliBv(bv);
  if (!normalized) return '';
  const url = new URL(playerBase || BILIBILI_PLAYER_BASE);
  url.searchParams.set('bvid', normalized);
  url.searchParams.set('autoplay', '0');
  url.searchParams.set('danmaku', '0');
  return url.toString();
}

export function bilibiliWatchUrl(bv: string): string {
  const normalized = extractBilibiliBv(bv);
  return normalized ? `https://www.bilibili.com/video/${normalized}` : '';
}

export function safePlatformWatchUrl(raw: string | undefined, roots: string[]): string {
  const text = String(raw ?? '').trim();
  if (!text) return '';
  try {
    const url = new URL(text);
    if (url.protocol !== 'https:') return '';
    if (!roots.some((root) => hostMatches(url.hostname, root))) return '';
    return url.toString();
  } catch {
    return '';
  }
}

export function safeDouyinUrl(raw?: string): string {
  return safePlatformWatchUrl(raw, ['douyin.com', 'iesdouyin.com']);
}

export function safeXiaohongshuUrl(raw?: string): string {
  return safePlatformWatchUrl(raw, ['xiaohongshu.com', 'xhslink.com']);
}

export function workPlayerSrc(
  work: { bilibiliBv?: string; videoUrl?: string },
  playerBase = BILIBILI_PLAYER_BASE,
): string {
  const bv = extractBilibiliBv(work.bilibiliBv);
  if (bv) return bilibiliEmbedUrl(bv, playerBase);
  return work.videoUrl || '';
}

export function listPlayableVideos<T extends { mediaType?: string; bilibiliBv?: string; videoUrl?: string; publishedAt?: string }>(
  works: T[],
): T[] {
  return works
    .filter((work) => work.mediaType === 'video' && Boolean(extractBilibiliBv(work.bilibiliBv) || work.videoUrl))
    .sort((a, b) => String(b.publishedAt ?? '').localeCompare(String(a.publishedAt ?? '')));
}

export function isAllowedPlayerSrc(raw: string, origin: string): boolean {
  try {
    const url = new URL(raw, origin);
    if (url.protocol !== 'https:' && url.protocol !== 'http:') return false;
    if (url.origin === origin && /\.(mp4|webm|ogg)$/i.test(url.pathname)) return true;
    return url.protocol === 'https:' && url.hostname === 'player.bilibili.com' && url.pathname === '/player.html';
  } catch {
    return false;
  }
}
