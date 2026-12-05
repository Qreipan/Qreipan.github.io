# 我的博客

基于 **Hexo 8 + Fluid 主题** 的静态博客，源码托管在 GitHub，由 **GitHub Actions** 自动构建并发布到 **GitHub Pages**。

---

## 一、本地预览

```bash
npm install          # 首次或依赖变更后执行
npm run server       # 打开 http://localhost:4000/blog/
```

> **注意访问路径**：`_config.yml` 中的 `url` 带 `/blog` 后缀，Hexo 会把它当作站点根路径，
> 所以本地预览地址是 `http://localhost:4000/blog/`，直接访问 `http://localhost:4000/` 是 404。
> 如果你最终用 `用户名.github.io` 仓库，把 `url` 改成不带后缀的形式，本地地址就是 `http://localhost:4000/`。

其他常用命令：

| 命令 | 作用 |
| --- | --- |
| `npm run new -- "标题"` | 新建文章，生成于 `source/_posts/` |
| `npx hexo new draft "标题"` | 新建草稿，存于 `source/_drafts/` |
| `npx hexo publish "标题"` | 把草稿转为正式文章 |
| `npm run clean` | 清理缓存与 `public/` |
| `npm run build` | 生成静态文件到 `public/` |

> 如果 `npm` 报 `EPERM ... npm-cache`，说明当前沙箱不允许写用户缓存目录，可临时指定缓存：
> `npm install --cache ./.npm-cache`

---

## 二、上线前必改的三处

1. **`_config.yml` → `url`**：改成你的真实站点地址。
   - 仓库名是 `blog`：`https://你的用户名.github.io/blog`
   - 仓库名是 `你的用户名.github.io`：`https://你的用户名.github.io`
2. **`_config.yml` → `title` / `author` / `subtitle`**：站点标题与作者名。
3. **`source/about/index.md`**：把 `Your Name`、GitHub 链接、邮箱换成你自己的。

主题外观调整写在 **`_config.fluid.yml`**，字段说明见 [Fluid 文档](https://hexo.fluid-dev.com/docs/)。

---

## 三、发布到 GitHub Pages（首次配置，约 5 分钟）

### 1. 安装 Git（本机目前未安装）

PowerShell 里执行：

```powershell
winget install --id Git.Git -e --source winget
```

安装后**重开终端**，`git --version` 能输出版本号即可。

### 2. 在 GitHub 创建仓库

新建一个 **Public** 仓库，名字建议 `blog`（想要 `https://用户名.github.io` 这种无后缀地址，仓库名必须叫 `用户名.github.io`）。

不要勾选 "Add a README file"，保持空仓库。

### 3. 初始化并推送

在 `blog` 目录下执行（把 `YOURNAME` 换成你的用户名）：

```bash
git init -b main
git add .
git commit -m "chore: init hexo blog"
git remote add origin https://github.com/YOURNAME/blog.git
git push -u origin main
```

### 4. 开启 Pages

仓库页面 → **Settings** → **Pages** → **Build and deployment**：

- **Source** 选择 **GitHub Actions**（不是 Deploy from a branch）

然后到 **Actions** 标签页看 `Deploy Hexo site to GitHub Pages` 这次运行，绿色对勾即发布成功。地址形如：

```
https://YOURNAME.github.io/blog
```

### 5. 之后每次发布

```bash
git add .
git commit -m "post: 文章标题"
git push
```

Actions 自动构建发布，通常 1～2 分钟。

---

## 四、目录结构

```
blog/
├─ .github/workflows/pages.yml   # 自动部署工作流
├─ scaffolds/                    # 新文章/新页面的模板
├─ source/
│  ├─ _posts/                    # 文章（Markdown）
│  ├─ _drafts/                   # 草稿
│  └─ about/index.md             # 关于页
├─ themes/                       # 主题（Fluid 通过 npm 安装，在 node_modules 中）
├─ _config.yml                   # 站点配置
├─ _config.fluid.yml             # 主题配置
└─ package.json
```

`node_modules/`、`public/`、`db.json` 已在 `.gitignore` 中，不会被提交。

---

## 五、可选：绑定自己的域名

1. 域名 DNS 添加 CNAME 记录指向 `YOURNAME.github.io`；
2. 仓库 Settings → Pages → Custom domain 填入域名，勾选 Enforce HTTPS；
3. 把项目根目录 `source/CNAME` 文件内容写为你的域名（保证每次构建不丢失）。

---

## 六、常见问题

| 现象 | 处理 |
| --- | --- |
| Actions 构建失败提示 `npm ci` 找不到 lock 文件 | 本地执行 `npm install` 后把 `package-lock.json` 一起提交 |
| 页面样式 404、CSS 加载失败 | `_config.yml` 的 `url` 与实际访问地址不一致（尤其仓库名带后缀时） |
| 推送后 Pages 仍是旧内容 | 看 Actions 是否成功；Pages 部署有缓存，等 1 分钟强制刷新 |
| 中文乱码 | 确认文件为 UTF-8 编码；`_config.yml` 的 `language` 为 `zh-CN` |
| `npm install` 报 `EPERM ... spawn` 或 `postinstall` 失败 | 受限于受限环境无法启动子进程，改用 `npm install --ignore-scripts`（本项目已验证可正常构建） |
| 本地首页 404，`/blog/` 下有内容 | 见"本地预览"一节的根路径说明 |
