---
slug: hemodialysis-management-system
title: 血透室管理系统
titleEn: Hemodialysis Unit Management System
category: apps
subCategory: systems
kind: project
description: 自研血透室工作台，将患者建档、排班、处方与医嘱、透析记录和质控报表串成一条可追溯的工作流。
descriptionEn: A self-built clinical workspace linking patient profiles, scheduling, prescriptions and orders, treatment records, and quality reporting.
cover: /images/works/hemodialysis-management-system.svg
tags: [软件开发, 血液透析, 医疗系统, 临床工作流, 质量控制]
year: 2026
featured: true
status: published
aiGenerated: true
audience: professional
allowDownload: false
source: 自主设计与开发；案例依据已实现的业务流程编写。
copyright: 个人软件作品。实际运行截图仅含虚构数据；展示文案和封面示意图含 AI 辅助。
mediaType: app
previewImages:
  - /images/works/hemodialysis-screens/dashboard.webp
  - /images/works/hemodialysis-screens/schedule.webp
  - /images/works/hemodialysis-screens/treatment.webp
  - /images/works/hemodialysis-screens/quality.webp
techStack: [React, TypeScript, Ant Design, Node.js, Express, PostgreSQL, Redis]
medicalScene: true
createdAt: "2026-10-01"
publishedAt: "2026-12-20"
---

## 为什么做这个系统

透析不是一次孤立的表单录入。治疗前要确认班次、机位、有效处方和当日医嘱，治疗中要记录观察与执行情况，月底还要回看质控数据。如果这些信息分散在不同台账里，交接时就得重新核对。这个系统以一次透析治疗为主线，把各环节的记录关联起来。

## 三个设计取舍

- **在排班阶段发现冲突。** 调整班次或机位时校验分区匹配和占用情况，避免把冲突留到治疗现场。
- **带入信息，保留人工确认。** 录入时载入有效处方，根据频次筛选当次应执行的医嘱，由护理人员核对并记录执行情况。系统不会把带入视为已执行。
- **让日常记录可用于质控。** 治疗记录、执行记录与后续预警、常规指标及月度报表相衔接，便于追溯与复核。

## 技术实现

前端采用 React、TypeScript 和 Ant Design 构建工作台；后端使用 Node.js 和 Express 处理业务规则，以 PostgreSQL 关联排班、处方、医嘱与治疗记录，并使用 Redis 支持缓存和会话管理相关能力。业务操作按角色授权，关键变更保留审计记录。
