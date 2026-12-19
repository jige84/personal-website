/** 站点级配置。资源根地址集中在这里，迁移托管时只改本文件。 */
export const siteConfig = {
  name: '任计阁',
  nameEn: 'Ren Jige',
  identity: '医生 · 中西医结合内科 · 血液净化与医学教育方向',
  identityEn: 'Physician · Integrated Chinese and Western internal medicine · Blood purification and medical education',
  tagline: '医学专业作品、AIGC 创作与自主应用，集中在这一处查看。',
  taglineEn: 'Medical works, AIGC creations, and self-built apps in one place.',
  email: 'ren15630076500@163.com',
  github: 'https://github.com/jige84/personal-website',
  extraLinks: [] as { label: string; labelEn: string; href: string }[],
  resumePdf: '/documents/resume-renjige.pdf',
  photo: '/images/profile-renjige.webp',
  assetBase: '',
  fileBase: '',
  videoEmbedBase: '',
  disclaimerZh:
    '本站内容为个人专业学习与创作成果分享，不构成诊疗建议，不能替代面诊。疾病诊疗请遵医嘱。内容含 AI 生成部分时已单独标注。',
  disclaimerEn:
    'This site shares personal professional study and creative work. It is not medical advice and does not replace clinical care.',
};

export function resolveAsset(path: string): string {
  if (!path) return path;
  if (/^https?:\/\//.test(path)) return path;
  return `${siteConfig.assetBase}${path}`;
}

export function resolveFile(path: string): string {
  if (!path) return path;
  if (/^https?:\/\//.test(path)) return path;
  return `${siteConfig.fileBase}${path}`;
}
