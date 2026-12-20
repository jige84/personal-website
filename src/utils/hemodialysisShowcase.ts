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
    ? { label: 'Flagship project', action: 'Explore the dialysis workspace', caseStudy: 'Read the case study' }
    : { label: '主打项目', action: '查看血透室管理系统', caseStudy: '查看产品案例' };
}
