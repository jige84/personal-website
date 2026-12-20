const KEY_ORDER = [
  'slug',
  'title',
  'titleEn',
  'category',
  'subCategory',
  'kind',
  'description',
  'descriptionEn',
  'cover',
  'tags',
  'year',
  'featured',
  'status',
  'aiGenerated',
  'audience',
  'allowDownload',
  'source',
  'copyright',
  'mediaType',
  'fileUrl',
  'videoUrl',
  'bilibiliBv',
  'douyinUrl',
  'xiaohongshuUrl',
  'previewImages',
  'techStack',
  'medicalScene',
  'placeholder',
  'createdAt',
  'publishedAt',
];

function parseScalar(raw) {
  const value = raw.trim();
  if (value === 'true') return true;
  if (value === 'false') return false;
  if (/^-?\d+$/.test(value)) return Number(value);
  if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
    return value.slice(1, -1);
  }
  return value;
}

function parseInlineArray(raw) {
  const inner = raw.trim().slice(1, -1).trim();
  if (!inner) return [];
  return inner.split(',').map((item) => parseScalar(item));
}

export function parseWorkMarkdown(text) {
  const normalized = text.replace(/^\uFEFF/, '');
  const match = normalized.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/);
  if (!match) throw new Error('作品文件缺少 frontmatter');
  const data = {};
  const lines = match[1].split(/\r?\n/);
  for (let i = 0; i < lines.length; i += 1) {
    const line = lines[i];
    if (!line.trim()) continue;
    const listItem = line.match(/^\s+-\s+(.*)$/);
    if (listItem) throw new Error('列表字段缺少键名');
    const kv = line.match(/^([A-Za-z][A-Za-z0-9]*)\s*:\s*(.*)$/);
    if (!kv) throw new Error(`无法解析字段：${line}`);
    const [, key, rest] = kv;
    if (rest === '') {
      const items = [];
      while (i + 1 < lines.length && /^\s+-\s+/.test(lines[i + 1])) {
        i += 1;
        items.push(parseScalar(lines[i].replace(/^\s+-\s+/, '')));
      }
      data[key] = items;
    } else if (rest.startsWith('[') && rest.endsWith(']')) {
      data[key] = parseInlineArray(rest);
    } else {
      data[key] = parseScalar(rest);
    }
  }
  return { data, body: match[2].replace(/^\r?\n/, '').replace(/\s+$/, '') };
}

function needsQuotes(value) {
  return value === '' || /[:#\[\]{},&*?]|^\s|\s$/.test(value) || /^(true|false|null|\d+)$/.test(value);
}

function dumpScalar(value) {
  if (typeof value === 'boolean' || typeof value === 'number') return String(value);
  const text = String(value ?? '');
  return needsQuotes(text) ? JSON.stringify(text) : text;
}

function dumpArray(key, values) {
  if (key === 'previewImages') {
    return [`${key}:`, ...values.map((item) => `  - ${dumpScalar(item)}`)].join('\n');
  }
  return `${key}: [${values.map((item) => dumpScalar(item)).join(', ')}]`;
}

export function stringifyWorkMarkdown(data, body) {
  const lines = ['---'];
  for (const key of KEY_ORDER) {
    if (!(key in data) || data[key] === undefined || data[key] === null || data[key] === '') continue;
    const value = data[key];
    if (Array.isArray(value)) {
      if (value.length === 0) continue;
      lines.push(dumpArray(key, value));
    } else {
      lines.push(`${key}: ${dumpScalar(value)}`);
    }
  }
  lines.push('---', '', String(body ?? '').trim(), '');
  return lines.join('\n');
}
