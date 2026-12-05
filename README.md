# Blog

基于 **Hexo 8 + Fluid 主题** 的静态博客。源码托管于 GitHub，由 **GitHub Actions** 自动构建并发布到 **GitHub Pages**：没有服务器、没有数据库，推送到 GitHub 即发布。

站点地址：<https://qreipan.github.io>

## 新手：发一篇文章（四步）

不需要记命令，双击 `tools\` 里的三个文件即可：

| 步骤 | 双击这个文件 | 做什么 |
| --- | --- | --- |
| 1 | `tools\1-新文章.cmd` | 输入标题，自动创建文件并用编辑器打开 |
| 2 | — | 写正文，保存（Ctrl+S） |
| 3 | `tools\2-本地预览.cmd` | 浏览器打开 `http://localhost:4000` 看效果 |
| 4 | `tools\3-发布上线.cmd` | 自动构建并推送到 GitHub，1-2 分钟后线上生效 |

第一次使用前先双击一次 `tools\0-首次推送.cmd`（配置身份、登录 GitHub、完成首次推送），之后就不用再碰它了。

完整说明见 [新手操作手册](docs/新手操作.md)。

## 常用命令（进阶）

```bash
npm install                                                     # 首次安装依赖
powershell -ExecutionPolicy Bypass -File tools/dev.ps1           # 本地预览
powershell -ExecutionPolicy Bypass -File tools/new-post.ps1      # 新建文章（不带参数会提示输入标题）
powershell -ExecutionPolicy Bypass -File tools/publish.ps1       # 构建 + 提交 + 推送
powershell -ExecutionPolicy Bypass -File tools/build.ps1 -Clean   # 只构建，检查是否有报错
```

VSCode 里 `Ctrl+Shift+B` 可直接运行 `blog: dev`，其余任务在 `.vscode/tasks.json`。

> 预览路径由 `_config.yml` 的 `url` 决定：本站是 `https://qreipan.github.io`，根路径为 `/`。若以后改成 `用户名.github.io/blog` 这类带后缀的地址，预览路径也要相应带上 `/blog/`。

## 目录结构

```
.
├─ .github/workflows/pages.yml   自动部署流水线
├─ .vscode/                      编辑器设置 / 推荐扩展 / 任务
├─ docs/                         新手操作、上线手册、写作规范、主题定制
├─ scaffolds/                    新文章、新页面、草稿的模板
├─ tools/                        一键脚本（双击 .cmd 即可）
├─ source/
│  ├─ _posts/                    文章（Markdown）
│  ├─ _drafts/                   草稿
│  └─ about/index.md             关于页
├─ _config.yml                   站点配置（url、作者、分页）
├─ _config.fluid.yml             主题配置（外观、导航、搜索）
└─ package.json
```

`node_modules/`、`public/`、`db.json`、`.npm-cache/` 已在 `.gitignore` 中，不会被提交。

## 文档

| 文档 | 什么时候看 |
| --- | --- |
| [新手操作](docs/新手操作.md) | 第一次用，不知道怎么发文章 |
| [文章管理](docs/文章管理.md) | 分类怎么加、文章怎么删、标签页怎么恢复 |
| [上线手册](docs/上线手册.md) | 首次部署、开 Pages、绑域名、出故障 |
| [写作规范](docs/写作规范.md) | 字段、命名、摘要、图片、提交信息的规矩 |
| [主题定制](docs/主题定制.md) | 改配色、导航、头图，升级主题后怎么比对配置 |

## 约定

- 分支 `main`；提交信息用 `post:` / `feat:` / `docs:` / `chore:` / `fix:` 前缀；
- 依赖锁文件 `package-lock.json` 必须提交，Actions 用 `npm ci` 安装；
- 站点配置改动后需重启预览，构建异常时先 `hexo clean`；
- `public/` 是构建产物，不要手改，也不要提交。
