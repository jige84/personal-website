const BV_PATTERN = /^BV[0-9A-Za-z]{10}$/;
const BV_IN_TEXT = /BV[0-9A-Za-z]{10}/;

function hostMatches(hostname, root) {
  return hostname === root || hostname.endsWith(`.${root}`);
}

export function extractBilibiliBv(raw) {
  const text = String(raw ?? '').trim();
  if (!text) return '';
  if (BV_PATTERN.test(text)) return text;
  const match = text.match(BV_IN_TEXT);
  return match && BV_PATTERN.test(match[0]) ? match[0] : '';
}

export function safePlatformWatchUrl(raw, roots) {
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

export function normalizeVideoFields(input) {
  const rawBv = String(input.bilibiliBv ?? '').trim();
  const bilibiliBv = extractBilibiliBv(rawBv);
  if (rawBv && !bilibiliBv) throw new Error('B 站视频请只填写 BV 号，例如 BV1xx411c7mD');

  const rawDouyin = String(input.douyinUrl ?? '').trim();
  const douyinUrl = safePlatformWatchUrl(rawDouyin, ['douyin.com', 'iesdouyin.com']);
  if (rawDouyin && !douyinUrl) throw new Error('抖音链接须为 https 的 douyin.com 或 iesdouyin.com 地址');

  const rawXhs = String(input.xiaohongshuUrl ?? '').trim();
  const xiaohongshuUrl = safePlatformWatchUrl(rawXhs, ['xiaohongshu.com', 'xhslink.com']);
  if (rawXhs && !xiaohongshuUrl) throw new Error('小红书链接须为 https 的 xiaohongshu.com 或 xhslink.com 地址');

  return { bilibiliBv, douyinUrl, xiaohongshuUrl };
}
