import { getCollection } from 'astro:content';
import type { WorkRecord } from './works';
import { isPublished, sortByPublishedDesc } from './works';

export async function loadPublishedWorks(): Promise<WorkRecord[]> {
  const entries = await getCollection('works');
  const works = entries.map((entry) => ({
    ...entry.data,
    body: entry.body ?? '',
  })) as WorkRecord[];
  return sortByPublishedDesc(works.filter(isPublished));
}

export async function loadWorkBySlug(slug: string): Promise<WorkRecord | undefined> {
  const works = await loadPublishedWorks();
  return works.find((work) => work.slug === slug);
}
