import type { Lang } from '../utils/works';

export const ui = {
  zh: {
    home: '首页',
    medical: '医学专业作品',
    aigc: 'AIGC 创作',
    apps: '应用与产品',
    about: '关于我',
    resume: '简历',
    contact: '联系合作',
    featured: '精选作品',
    latest: '最新作品',
    abilities: '个人能力',
    experience: '个人经历',
    search: '搜索作品',
    all: '全部',
    year: '年份',
    tags: '标签',
    audience: '受众',
    professional: '专业内容 · 供医务人员参考',
    public: '科普内容 · 不替代诊疗建议',
    aiGenerated: 'AI 生成内容',
    download: '下载文件',
    preview: '在线预览',
    openFile: '新窗口打开',
    related: '相关作品',
    placeholder: '样板占位内容，正式素材就绪后替换',
    noEnglishBody: 'English version in preparation',
    empty: '暂无符合条件的作品',
    contactPending: '联系渠道将在配置完成后显示。',
    resumePdfPending: '简历 PDF 尚未提供，可先阅读本页结构化内容。',
    videoPending: '视频即将发布。当前仅展示封面与说明。',
    playVideo: '点击播放',
    source: '出处与声明',
    back: '返回列表',
    langSwitch: 'English',
    menu: '菜单',
    abilitiesItems: ['医学专业', '内容设计', 'AIGC 创作', '软件开发'],
    experienceText: '长期从事血液净化与肾内科相关临床、教学与患者教育，并自主设计医学辅助工具与数字产品。公开经历不含医院名称与行政职务。',
  },
  en: {
    home: 'Home',
    medical: 'Medical Works',
    aigc: 'AI Creations',
    apps: 'Apps & Products',
    about: 'About',
    resume: 'Resume',
    contact: 'Contact',
    featured: 'Featured works',
    latest: 'Latest works',
    abilities: 'Capabilities',
    experience: 'Experience',
    search: 'Search works',
    all: 'All',
    year: 'Year',
    tags: 'Tags',
    audience: 'Audience',
    professional: 'Professional · For clinicians',
    public: 'Public education · Not medical advice',
    aiGenerated: 'AI-generated content',
    download: 'Download',
    preview: 'Preview',
    openFile: 'Open in new window',
    related: 'Related works',
    placeholder: 'Placeholder sample. Official assets will replace this later.',
    noEnglishBody: 'English version in preparation',
    empty: 'No matching works',
    contactPending: 'Contact channels will appear after they are configured.',
    resumePdfPending: 'The resume PDF is not available yet. The structured resume on this page can be read first.',
    videoPending: 'The video will be published later. Only the cover and summary are shown now.',
    playVideo: 'Play video',
    source: 'Source and notices',
    back: 'Back to list',
    langSwitch: '中文',
    menu: 'Menu',
    abilitiesItems: ['Clinical practice', 'Instructional design', 'AIGC creation', 'Software development'],
    experienceText: 'Clinical, teaching, and patient-education work in blood purification and nephrology, plus self-built medical tools and digital products. Hospital names and administrative titles are omitted.',
  },
} as const;

export function t(lang: Lang) {
  return ui[lang];
}

export function switchLangPath(pathname: string, lang: Lang): string {
  const normalized = pathname.replace(/\/404(?:\.html)?\/?$/, '/404/');
  if (lang === 'zh') {
    if (normalized === '/' || normalized === '') return '/en/';
    return `/en${normalized.endsWith('/') ? normalized : `${normalized}/`}`;
  }
  const stripped = normalized.replace(/^\/en/, '') || '/';
  return stripped.endsWith('/') ? stripped : `${stripped}/`;
}

export const subCategoryLabel: Record<string, { zh: string; en: string }> = {
  handouts: { zh: '教学讲义 / 课件', en: 'Handouts' },
  guidelines: { zh: '指南与共识解读', en: 'Guideline notes' },
  videos: { zh: '宣教视频', en: 'Education videos' },
  posters: { zh: '宣教展板', en: 'Posters' },
  slides: { zh: '课件', en: 'Slides' },
  images: { zh: 'AI 图像', en: 'AI images' },
  shorts: { zh: 'AI 视频 / 短片', en: 'AI videos' },
  assets: { zh: '角色与场景资产', en: 'Character and scene assets' },
  notes: { zh: '方法说明', en: 'Method notes' },
  systems: { zh: '医疗系统', en: 'Clinical systems' },
  learning: { zh: '学习类应用', en: 'Learning apps' },
  tools: { zh: '临床小工具', en: 'Clinical tools' },
};
