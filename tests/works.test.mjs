import test from 'node:test';
import assert from 'node:assert/strict';
import {
  canDownload,
  filterWorks,
  needsDisclaimer,
} from '../src/utils/works.ts';

const sample = [
  {
    slug: 'a',
    title: '高磷讲义',
    titleEn: 'Phosphate',
    category: 'medical',
    subCategory: 'handouts',
    description: '教学',
    descriptionEn: 'Teaching',
    tags: ['血液透析'],
    year: 2026,
    status: 'published',
    audience: 'professional',
    allowDownload: true,
    fileUrl: '/a.pdf',
  },
  {
    slug: 'b',
    title: '宣教片',
    titleEn: 'Education',
    category: 'medical',
    subCategory: 'videos',
    description: '公众',
    descriptionEn: 'Public',
    tags: ['宣教'],
    year: 2025,
    status: 'published',
    audience: 'public',
    medicalScene: false,
  },
  {
    slug: 'c',
    title: '隐藏课件',
    titleEn: 'Hidden',
    category: 'medical',
    subCategory: 'handouts',
    description: 'hidden',
    descriptionEn: 'hidden',
    tags: ['课件'],
    year: 2026,
    status: 'hidden',
    audience: 'professional',
  },
];

test('未发布作品不会进入公开筛选结果', () => {
  const result = filterWorks(sample, { category: 'medical' });
  assert.equal(result.length, 2);
  assert.equal(result.some((work) => work.slug === 'c'), false);
});

test('关键词和年份可以同时过滤', () => {
  const result = filterWorks(sample, { query: '高磷', year: 2026 });
  assert.deepEqual(result.map((work) => work.slug), ['a']);
});

test('关键词可以匹配标签', () => {
  const result = filterWorks(sample, { query: '血液透析' });
  assert.deepEqual(result.map((work) => work.slug), ['a']);
});

test('公众作品和医疗场景应用需要免责声明', () => {
  assert.equal(needsDisclaimer(sample[1]), true);
  assert.equal(needsDisclaimer({ audience: 'professional', medicalScene: true }), true);
  assert.equal(needsDisclaimer({ audience: 'professional', medicalScene: false }), false);
});

test('只有授权且存在文件时才允许下载', () => {
  assert.equal(canDownload(sample[0]), true);
  assert.equal(canDownload({ allowDownload: false, fileUrl: '/a.pdf' }), false);
});
