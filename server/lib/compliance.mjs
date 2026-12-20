const BLOCKED_NAME = /(指南原文|共识原文|guideline[-_ ]?full|full[-_ ]?text)/i;
const HOSPITAL_HINT = /(医院|附属医院|人民医院|中医院)/;
const PHONE_HINT = /1\d{10}/;

export function assertSafeUploadName(filename) {
  if (BLOCKED_NAME.test(filename)) {
    throw new Error('禁止上传指南或共识原文文件');
  }
}

export function collectPublishIssues(work) {
  const issues = [];
  const text = [work.title, work.description, work.source, work.copyright, work.body].join('\n');
  if (!work.title || !work.description || !work.source || !work.copyright) {
    issues.push('发布前须填写标题、简介、出处和版权说明');
  }
  if (!work.audience) issues.push('发布前须标记专业或公众受众');
  const hospitalMentions = text.replace(/不含医院名称|无医院名称|去除医院名称/g, '');
  if (HOSPITAL_HINT.test(hospitalMentions)) issues.push('公开内容不能出现医院名称');
  if (!work.cover) issues.push('发布前须设置封面');
  if (PHONE_HINT.test(text)) issues.push('公开内容不能出现电话号码');
  const tags = Array.isArray(work.tags) ? work.tags.join(' ') : '';
  if (/(指南|共识)/.test(tags) && work.allowDownload && work.fileUrl) {
    issues.push('指南或共识解读不得提供原文下载');
  }
  if (work.category === 'medical' && work.mediaType === 'document' && (work.allowDownload || work.fileUrl)) {
    issues.push('医学文档不提供下载');
  }
  if (work.aiGenerated !== true && work.aiGenerated !== false) {
    issues.push('须标明是否含 AI 生成内容');
  }
  return issues;
}
