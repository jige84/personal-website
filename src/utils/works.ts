export type Lang = 'zh' | 'en';
export type WorkCategory = 'medical' | 'aigc' | 'apps';
export type WorkStatus = 'draft' | 'published' | 'hidden';

export interface WorkFrontmatter {
  slug: string;
  title: string;
  titleEn: string;
  category: WorkCategory;
  subCategory: string;
  kind: 'project' | 'resource';
  description: string;
  descriptionEn: string;
  cover: string;
  tags: string[];
  year: number;
  featured: boolean;
  status: WorkStatus;
  aiGenerated: boolean;
  audience: 'professional' | 'public';
  allowDownload: boolean;
  source: string;
  copyright: string;
  mediaType: 'document' | 'video' | 'image' | 'gallery' | 'app';
  fileUrl?: string;
  videoUrl?: string;
  bilibiliBv?: string;
  douyinUrl?: string;
  xiaohongshuUrl?: string;
  previewImages?: string[];
  techStack?: string[];
  medicalScene?: boolean;
  placeholder?: boolean;
  createdAt: string;
  publishedAt: string;
}

export interface WorkRecord extends WorkFrontmatter {
  body: string;
}

export function isPublished(work: Pick<WorkFrontmatter, 'status'>): boolean {
  return work.status === 'published';
}

export function filterWorks(
  works: WorkRecord[],
  options: {
    category?: WorkCategory;
    query?: string;
    tag?: string;
    year?: number;
    subCategory?: string;
    audience?: 'professional' | 'public';
  },
): WorkRecord[] {
  const query = options.query?.trim().toLowerCase() ?? '';
  return works.filter((work) => {
    if (!isPublished(work)) return false;
    if (options.category && work.category !== options.category) return false;
    if (options.subCategory && work.subCategory !== options.subCategory) return false;
    if (options.tag && !work.tags.includes(options.tag)) return false;
    if (options.year && work.year !== options.year) return false;
    if (options.audience && work.audience !== options.audience) return false;
    if (!query) return true;
    const haystack = [work.title, work.titleEn, work.description, work.descriptionEn, work.tags.join(' ')]
      .join(' ')
      .toLowerCase();
    return haystack.includes(query);
  });
}

export function sortByPublishedDesc(works: WorkRecord[]): WorkRecord[] {
  return [...works].sort((a, b) => b.publishedAt.localeCompare(a.publishedAt));
}

export function localizedTitle(work: WorkFrontmatter, lang: Lang): string {
  return lang === 'en' ? work.titleEn || work.title : work.title;
}

export function localizedDescription(work: WorkFrontmatter, lang: Lang): string {
  return lang === 'en' ? work.descriptionEn || work.description : work.description;
}

export function workPath(work: Pick<WorkFrontmatter, 'category' | 'slug'>, lang: Lang): string {
  const prefix = lang === 'en' ? '/en' : '';
  return `${prefix}/${work.category}/${work.slug}/`;
}

export function listPath(category: WorkCategory | 'home', lang: Lang): string {
  const prefix = lang === 'en' ? '/en' : '';
  if (category === 'home') return `${prefix}/` || '/';
  return `${prefix}/${category}/`;
}

export function needsDisclaimer(work: WorkFrontmatter): boolean {
  return work.audience === 'public' || Boolean(work.medicalScene);
}

export function canDownload(work: WorkFrontmatter): boolean {
  if (work.category === 'medical' && work.mediaType === 'document') return false;
  return Boolean(work.allowDownload && work.fileUrl);
}

export function showsDocumentFile(work: WorkFrontmatter): boolean {
  return work.mediaType === 'document' && Boolean(work.fileUrl) && work.category !== 'medical';
}

export function showsNotesRequest(work: WorkFrontmatter): boolean {
  return work.category === 'medical' && work.mediaType === 'document';
}

export function isMedicalTextWork(work: Pick<WorkFrontmatter, 'category' | 'mediaType'>): boolean {
  return work.category === 'medical' && work.mediaType === 'document';
}

export function contactPath(lang: Lang): string {
  return lang === 'en' ? '/en/contact/' : '/contact/';
}

export function uniqueTags(works: WorkRecord[]): string[] {
  return [...new Set(works.flatMap((work) => work.tags))].sort();
}

export function uniqueYears(works: WorkRecord[]): number[] {
  return [...new Set(works.map((work) => work.year))].sort((a, b) => b - a);
}

export function uniqueSubCategories(works: Pick<WorkRecord, 'subCategory'>[]): string[] {
  return [...new Set(works.map((work) => work.subCategory))];
}

export const AIGC_SUBCATEGORY_ORDER = ['videos', 'images', 'assets', 'shorts'] as const;

export function orderedSubCategories(
  works: Pick<WorkRecord, 'subCategory'>[],
  preferred: readonly string[] = [],
): string[] {
  const present = uniqueSubCategories(works);
  const ordered = preferred.filter((key) => present.includes(key));
  const rest = present.filter((key) => !ordered.includes(key)).sort();
  return [...ordered, ...rest];
}

export function groupWorksBySubCategory<T extends Pick<WorkRecord, 'subCategory'>>(
  works: T[],
  preferred: readonly string[] = [],
): { subCategory: string; works: T[] }[] {
  return orderedSubCategories(works, preferred).map((subCategory) => ({
    subCategory,
    works: works.filter((work) => work.subCategory === subCategory),
  }));
}
