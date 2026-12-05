/*!
 * 没有任何文章时，仍然生成一个空的首页。
 * Hexo 的 index 生成器在 posts 为空时不会产出 index.html，
 * 导致站点首页 404。这里补一个空列表页面，有文章时自动让位。
 */
hexo.extend.generator.register('empty-index', function (locals) {
  if (locals.posts.length > 0) return;

  return {
    path: 'index.html',
    layout: ['index', 'archive', 'page'],
    data: {
      posts: locals.posts,
      current: 1,
      total: 1,
      prev: 0,
      next: 0,
      prev_link: '',
      next_link: '',
      base: '',
      path: ''
    }
  };
});
