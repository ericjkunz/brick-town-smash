// Brick Town Smash glitch relay (a Cloudflare Worker).
// The app sends a small report here and this passes it to Sentry. It exists so that Sentry never sees a
// child's IP address: a brand new request is made, with only the fields listed below and none of the sender's
// headers. Keep the Worker's logs turned off, and do not log or store anything here.
// Needs one secret, SENTRY_DSN, from the Sentry project's "Client Keys (DSN)" page.

const KINDS = { error: 'error', crash: 'fatal', freeze: 'error', restart: 'error', picture: 'error', slow: 'warning' };
const text = (v, max) => (typeof v === 'string' ? v.slice(0, max) : '');
const pick = (v, shape, other) => (typeof v === 'string' && shape.test(v) ? v : other);

// Safari stack lines look like: name@bricktown://game/index.html:120:15
function frames(stack) {
  return stack.split('\n').map(l => /^(.*?)@?([^@\/]*\.(?:html|js)):(\d+):(\d+)$/.exec(l.replace(/bricktown:\/\/game\//, '')))
    .filter(Boolean).slice(0, 30).reverse()
    .map(m => ({ function: m[1] || '?', filename: m[2], lineno: +m[3], colno: +m[4], in_app: m[2] === 'index.html' }));
}

export function makeEvent(r) {
  const kind = r.kind, message = text(r.message, 200) || 'Unknown', stack = frames(text(r.stack, 2000));
  const split = /^(\w*Error): (.*)$/s.exec(message);
  const value = { type: split ? split[1] : kind, value: split ? split[2] : message };
  if (stack.length) value.stacktrace = { frames: stack };
  const event = {
    event_id: crypto.randomUUID().replace(/-/g, ''),
    timestamp: Date.now() / 1000,
    platform: 'javascript',
    level: KINDS[kind],
    environment: 'app',
    release: 'bricktownsmash@' + pick(r.version, /^[\d.]{1,12} \(\d{1,8}\)$/, 'unknown').replace(' (', '+').replace(')', ''),
    exception: { values: [value] },
    tags: {
      kind,
      device: pick(r.device, /^(iPad|iPhone)$/, 'other'),
      ios: pick(r.ios, /^\d{1,3}\.\d{1,3}$/, 'unknown'),
    },
    sdk: { name: 'bricktownsmash.relay', version: '1.0.0', settings: { infer_ip: 'never' } },
  };
  if (kind !== 'error' && kind !== 'crash') event.fingerprint = [kind];
  return event;
}

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') return new Response(null, { status: 405 });
    const body = await request.text();
    if (body.length > 8000) return new Response(null, { status: 413 });
    let r;
    try { r = JSON.parse(body); } catch { return new Response(null, { status: 400 }); }
    if (!r || !Object.hasOwn(KINDS, r.kind)) return new Response(null, { status: 400 });

    const dsn = new URL(env.SENTRY_DSN), event = makeEvent(r);
    const sent = await fetch(`${dsn.origin}/api${dsn.pathname}/envelope/`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-sentry-envelope',
        'X-Sentry-Auth': `Sentry sentry_version=7, sentry_client=bricktownsmash.relay/1.0.0, sentry_key=${dsn.username}`,
      },
      body: [{ event_id: event.event_id }, { type: 'event' }, event].map(x => JSON.stringify(x)).join('\n'),
    });
    return new Response(null, { status: sent.ok ? 204 : 502 });
  },
};
