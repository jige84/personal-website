import test from 'node:test';
import assert from 'node:assert/strict';
import {
  canDownload,
  contactPath,
  filterWorks,
  needsDisclaimer,
  showsDocumentFile,
  showsNotesRequest,
  isMedicalTextWork,
  groupWorksBySubCategory,
  AIGC_SUBCATEGORY_ORDER,
} from '../src/utils/works.ts';
import { renderMarkdown } from '../src/utils/markdown.ts';
import { clampPage, pageCount, pageSlice } from '../src/utils/pagination.ts';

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

test('医学文档不提供下载或文件打开', () => {
  assert.equal(
    canDownload({
      category: 'medical',
      mediaType: 'document',
      allowDownload: true,
      fileUrl: '/documents/handouts/a.pdf',
    }),
    false,
  );
  assert.equal(
    showsDocumentFile({
      category: 'medical',
      mediaType: 'document',
      fileUrl: '/documents/handouts/a.pdf',
    }),
    false,
  );
});

test('AIGC 作品按固定分类顺序分组', () => {
  const groups = groupWorksBySubCategory(
    [
      { subCategory: 'assets' },
      { subCategory: 'videos' },
      { subCategory: 'images' },
      { subCategory: 'videos' },
    ],
    AIGC_SUBCATEGORY_ORDER,
  );
  assert.deepEqual(groups.map((group) => group.subCategory), ['videos', 'images', 'assets']);
  assert.equal(groups[0].works.length, 2);
});

test('医学列表只收录文字类讲义和解读', () => {
  assert.equal(isMedicalTextWork({ category: 'medical', mediaType: 'document' }), true);
  assert.equal(isMedicalTextWork({ category: 'medical', mediaType: 'video' }), false);
  assert.equal(isMedicalTextWork({ category: 'medical', mediaType: 'gallery' }), false);
  assert.equal(isMedicalTextWork({ category: 'aigc', mediaType: 'document' }), false);
});

test('医学文档详情页提示可通过联系页索取本人整理稿', () => {
  assert.equal(showsNotesRequest({ category: 'medical', mediaType: 'document' }), true);
  assert.equal(showsNotesRequest({ category: 'medical', mediaType: 'gallery' }), false);
  assert.equal(showsNotesRequest({ category: 'aigc', mediaType: 'document' }), false);
  assert.equal(contactPath('zh'), '/contact/');
  assert.equal(contactPath('en'), '/en/contact/');
});

test('分页会按页大小切分并限制页码', () => {
  const items = Array.from({ length: 28 }, (_, index) => index + 1);
  assert.equal(pageCount(28, 10), 3);
  assert.deepEqual(pageSlice(items, 1, 10), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
  assert.deepEqual(pageSlice(items, 3, 10), [21, 22, 23, 24, 25, 26, 27, 28]);
  assert.equal(clampPage(9, 3), 3);
  assert.equal(clampPage(0, 3), 1);
});

test('正文 Markdown 会渲染成可阅读的标题和列表', () => {
  const html = renderMarkdown('## 一、知识框架\n\n- 血清磷升高\n\n正文段落');
  assert.match(html, /<h2>一、知识框架<\/h2>/);
  assert.match(html, /<li>血清磷升高<\/li>/);
  assert.match(html, /<p>正文段落<\/p>/);
  assert.equal(html.includes('<script>'), false);
  assert.match(renderMarkdown('<script>alert(1)</script>'), /&lt;script&gt;/);
});
