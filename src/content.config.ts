import { defineCollection } from 'astro:content';
import { z } from 'astro/zod';
import { glob } from 'astro/loaders';

const works = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/works' }),
  schema: z.object({
    slug: z.string(),
    title: z.string(),
    titleEn: z.string(),
    category: z.enum(['medical', 'aigc', 'apps']),
    subCategory: z.string(),
    kind: z.enum(['project', 'resource']),
    description: z.string(),
    descriptionEn: z.string(),
    cover: z.string(),
    tags: z.array(z.string()),
    year: z.number(),
    featured: z.boolean(),
    status: z.enum(['draft', 'published', 'hidden']),
    aiGenerated: z.boolean(),
    audience: z.enum(['professional', 'public']),
    allowDownload: z.boolean(),
    source: z.string(),
    copyright: z.string(),
    mediaType: z.enum(['document', 'video', 'image', 'gallery', 'app']),
    fileUrl: z.string().optional(),
    videoUrl: z.string().optional(),
    bilibiliBv: z.string().regex(/^BV[0-9A-Za-z]{10}$/).optional(),
    douyinUrl: z.url().optional(),
    xiaohongshuUrl: z.url().optional(),
    previewImages: z.array(z.string()).optional(),
    techStack: z.array(z.string()).optional(),
    medicalScene: z.boolean().optional(),
    placeholder: z.boolean().optional(),
    createdAt: z.string(),
    publishedAt: z.string(),
  }),
});

export const collections = { works };
