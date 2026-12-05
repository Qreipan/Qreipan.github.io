---
title: 你好，世界
date: 2026-12-05 10:00:00
tags:
  - 随笔
  - Hexo
categories:
  - 建站
---

欢迎来到我的博客。这是第一篇文章，用来确认整条写作与发布流程是通的。

<!-- more -->

## 这个博客是怎么搭的

技术选型很简单，三个部分：

1. **Hexo** —— 把 Markdown 编译成静态网页；
2. **GitHub** —— 存放源码，文章天然有版本历史；
3. **GitHub Pages + Actions** —— 每次 `git push` 自动构建并发布。

没有数据库、没有服务器、没有续费提醒，一年的成本是 0 元。

## 写作流程

新建一篇文章：

```bash
npm run new -- "文章标题"
```

生成的 Markdown 文件在 `source/_posts/` 下，改完保存、提交、推送：

```bash
git add .
git commit -m "post: 你好，世界"
git push
```

一分钟左右，GitHub Actions 会自动把新版本发布到线上。

## 一些 Markdown 示例

行内代码 `console.log('hello')`，加粗 **重点**，斜体 *强调*，链接 [Hexo 文档](https://hexo.io/zh-cn/docs/)。

| 项目 | 说明 |
| --- | --- |
| 主机 | GitHub Pages |
| 构建 | GitHub Actions |
| 主题 | Fluid |

> 博客最重要的不是技术栈，而是持续写下去。

下一步：去读 `README.md`，把仓库地址、站点 URL、作者信息改成你自己的，然后开始写第二篇。
