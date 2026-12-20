function splitBuffer(buffer, separator) {
  const parts = [];
  let start = 0;
  while (start <= buffer.length) {
    const index = buffer.indexOf(separator, start);
    if (index === -1) {
      parts.push(buffer.subarray(start));
      break;
    }
    parts.push(buffer.subarray(start, index));
    start = index + separator.length;
  }
  return parts;
}

export function parseMultipart(buffer, contentType) {
  const match = /boundary=(?:"([^"]+)"|([^;]+))/i.exec(contentType || '');
  if (!match) throw new Error('缺少 multipart boundary');
  const boundary = Buffer.from(`--${match[1] || match[2]}`);
  const fields = {};
  const files = {};
  for (const part of splitBuffer(buffer, boundary)) {
    if (part.length < 4) continue;
    let chunk = part;
    if (chunk.subarray(0, 2).toString() === '\r\n') chunk = chunk.subarray(2);
    if (chunk.subarray(0, 2).toString() === '--') continue;
    const headerEnd = chunk.indexOf('\r\n\r\n');
    if (headerEnd === -1) continue;
    const header = chunk.subarray(0, headerEnd).toString('utf8');
    let body = chunk.subarray(headerEnd + 4);
    if (body.subarray(-2).toString() === '\r\n') body = body.subarray(0, -2);
    const nameMatch = /name="([^"]+)"/.exec(header);
    if (!nameMatch) continue;
    const filenameMatch = /filename="([^"]*)"/.exec(header);
    if (filenameMatch) {
      files[nameMatch[1]] = { filename: filenameMatch[1], buffer: body };
    } else {
      fields[nameMatch[1]] = body.toString('utf8');
    }
  }
  return { fields, files };
}
