/**
 * Shadow of the Dragon Queen: the site's Cloudflare Worker
 * --------------------------------------------------------
 * Cloudflare serves every file in dist/ itself. This runs only for an
 * address that is not a file: a folder. "/quests/" gives that folder's
 * index.html, and "/quests" redirects to "/quests/" so the page's relative
 * links resolve. Same as the first version of the Caelestis Worker.
 */
export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return new Response('Method not allowed', { status: 405, headers: { Allow: 'GET, HEAD' } });
    }

    const folder = url.pathname.endsWith('/') ? url.pathname : url.pathname + '/';
    const page = await env.ASSETS.fetch(new Request(new URL(folder + 'index.html', url), request));
    if (page.status === 404) {
      return new Response('Not found', { status: 404, headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
    }
    if (folder !== url.pathname) {
      // Collapse leading slashes: "//host" would redirect off the site.
      return new Response(null, { status: 301, headers: { Location: folder.replace(/^\/+/, '/') + url.search } });
    }
    return page;
  }
};
