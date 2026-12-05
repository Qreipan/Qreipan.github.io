# Blog

基于 **Hexo 8 + Fluid 主题** 的静态博客。源码托管于 GitHub，由 **GitHub Actions** 自动构建并发布到 **GitHub Pages**：没有服务器、没有数据库，`git push` 即发布。

## 快速开始

```bash
npm install                      # 首次
powershell -ExecutionPolicy Bypass -File tools/dev.ps1       # 本地预览 → http://localhost:4000/
```

> 预览路径由 `_config.yml` 的 `url` 决定：本站是 `https://qreipan.github.io`，根路径为 `/`。若以后改成 `用户名.github.io/blog` 这类带后缀的地址，预览路径也要相应带上 `/blog/`。

## 常用命令

| 命令 | 作用 |
| --- | --- |
| `powershell -ExecutionPolicy Bypass -File tools/dev.ps1` | 启动预览（可加 `-Port 4100`） |
| `powershell -ExecutionPolicy Bypass -File tools/new-post.ps1 "标题"` | 新建文章并打印路径 |
| `powershell -ExecutionPolicy Bypass -File tools/build.ps1 -Clean` | 生成静态文件到 `public/` |
| `powershell -ExecutionPolicy Bypass -File tools/publish.ps1 -Message "post: 标题"` | 构建 + 提交 + 推送，触发自动部署 |

VSCode 里 `Ctrl+Shift+B` 可直接运行 `blog: dev`，其余任务在 `.vscode/tasks.json`。

## 目录结构

```
.
├─ .github/workflows/pages.yml   自动部署流水线
├─ .vscode/                      编辑器设置 / 推荐扩展 / 任务
├─ docs/                         上线手册、写作规范、主题定制
├─ scaffolds/                    新文章、新页面、草稿的模板
├─ tools/                      dev / build / new-post / publish
├─ source/
│  ├─ _posts/                    文章（Markdown）
│  ├─ _drafts/                   草稿
│  └─ about/index.md             关于页
├─ _config.yml                   站点配置（url、作者、分页）
├─ _config.fluid.yml             主题配置（外观、导航、搜索）
└─ package.json
```

`node_modules/`、`public/`、`db.json`、`.npm-cache/` 已在 `.gitignore` 中。

## 文档

| 文档 | 什么时候看 |
| --- | --- |
| [上线手册](docs/上线手册.md) | 第一次部署、开 Pages、绑域名、出故障 |
| [写作规范](docs/写作规范.md) | 写文章前后的规矩：字段、命名、摘要、图片、提交信息 |
| [主题定制](docs/主题定制.md) | 改配色、导航、头图，以及升级主题后怎么比对配置 |

## 上线三步

1. 在 GitHub 建**空**公开仓库（`用户名.github.io` 或 `blog`）；
2. 改 `_config.yml` 的 `url` 为实际地址；
3. `git remote add origin <仓库地址>` 后 `git push -u origin main`，再到仓库 **Settings → Pages** 把 Source 设为 **GitHub Actions**。

详细步骤与排错见 [上线手册](docs/上线手册.md)。

## 约定

- 分支 `main`；提交信息用 `post:` / `feat:` / `docs:` / `chore:` / `fix:` 前缀；
- 依赖锁文件 `package-lock.json` 必须提交，Actions 用 `npm ci` 安装；
- 站点配置改动后需重启 `hexo server`，构建异常时先 `hexo clean`。
