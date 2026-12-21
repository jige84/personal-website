import type { Lang, WorkFrontmatter } from './works';

type ShowcaseCandidate = Pick<WorkFrontmatter, 'slug' | 'category' | 'status' | 'placeholder'>;

export function isHemodialysisShowcase(work: ShowcaseCandidate): boolean {
  return work.slug === 'hemodialysis-management-system'
    && work.category === 'apps'
    && work.status === 'published'
    && !work.placeholder;
}

export function hemodialysisShowcaseCopy(lang: Lang) {
  return lang === 'en'
    ? { label: 'Self-built system', caseStudy: 'Read the case study' }
    : { label: '自研系统', caseStudy: '查看产品案例' };
}
