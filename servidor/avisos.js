// Caixa de avisos do jogo: guarda os problemas que os jogadores mandam.
// Enviar é livre (com limite). Ler a lista e responder só com a chave; aqui fica apenas o embaralhado dela.
import { DurableObject } from 'cloudflare:workers';
const CHAVE_SHA = '87214dcae343ee6c6ace68e362754c5e5c93360574dc98101f1dcdf1f28cad16';
const CORS = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Methods': 'GET, POST, OPTIONS', 'Access-Control-Allow-Headers': 'Content-Type, X-Chave', 'Cache-Control': 'no-store' };
const resp = (o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { 'Content-Type': 'application/json; charset=utf-8', 'X-Content-Type-Options': 'nosniff', ...CORS } });
const txt = (v, n) => String(v ?? '').replace(/[\u0000-\u0008\u000b-\u001f\u007f]/g, ' ').slice(0, n);
async function temChave(req) {
  const b = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(req.headers.get('X-Chave') || ''));
  const h = [...new Uint8Array(b)].map(x => x.toString(16).padStart(2, '0')).join('');
  let d = h.length ^ CHAVE_SHA.length; for (let i = 0; i < h.length; i++) d |= h.charCodeAt(i) ^ CHAVE_SHA.charCodeAt(i);
  return d === 0;
}
export class Avisos extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env); this.uso = new Map(); this.zera = 0;
    ctx.storage.sql.exec("CREATE TABLE IF NOT EXISTS avisos (id TEXT PRIMARY KEY, t INTEGER, chave TEXT, n INTEGER, auto INTEGER, dados TEXT, estado TEXT, resposta TEXT, versao INTEGER)");
  }
  // o endereço de quem manda fica só na memória, para o limite por hora; nunca é gravado
  livre(ip) {
    const t = Date.now(); if (t > this.zera) { this.uso.clear(); this.zera = t + 3600e3; }
    const a = (this.uso.get(ip) || 0) + 1, g = (this.uso.get('*') || 0) + 1; this.uso.set(ip, a); this.uso.set('*', g); return a <= 12 && g <= 300;
  }
  guarda(ip, a) {
    if (!this.livre(ip)) return { erro: 'muitos avisos, tente mais tarde', s: 429 };
    const q = this.ctx.storage.sql, auto = a.auto ? 1 : 0;
    const d = { tipo: txt(a.tipo, 40), texto: txt(a.texto, 600), v: Math.max(0, Math.min(99999, a.v | 0)), lugar: txt(a.lugar, 80), pos: txt(a.pos, 40), quem: txt(a.quem, 80), onde: txt(a.onde, 60), erros: (Array.isArray(a.erros) ? a.erros : []).slice(0, 5).map(e => txt(e, 400)) };
    if (!d.texto && !d.tipo) return { erro: 'aviso vazio', s: 400 };
    const chave = auto ? 'e:' + d.v + ':' + (d.erros[0] || '') : '';
    if (auto) { const r = q.exec('SELECT id FROM avisos WHERE chave = ? LIMIT 1', chave).toArray()[0]; if (r) { q.exec('UPDATE avisos SET n = n + 1, t = ? WHERE id = ?', Date.now(), r.id); return { id: r.id }; } }
    q.exec("DELETE FROM avisos WHERE estado != 'novo' AND t < ?", Date.now() - 90 * 864e5);
    if (q.exec('SELECT COUNT(*) c FROM avisos').one().c >= 1000) return { erro: 'caixa cheia', s: 503 };
    const id = crypto.randomUUID();
    q.exec("INSERT INTO avisos VALUES (?, ?, ?, 1, ?, ?, 'novo', '', 0)", id, Date.now(), chave, auto, JSON.stringify(d)); return { id };
  }
  estado(id) { const r = this.ctx.storage.sql.exec('SELECT estado, resposta, versao FROM avisos WHERE id = ?', id).toArray()[0]; return r || { estado: 'sumiu' }; }
  lista(todos) { return this.ctx.storage.sql.exec('SELECT * FROM avisos ' + (todos ? '' : "WHERE estado = 'novo' ") + 'ORDER BY t DESC LIMIT 200').toArray().map(r => { const { dados, chave, ...o } = r; return { ...o, ...JSON.parse(dados) }; }); }
  responde(id, e, r, v) { return { mudou: this.ctx.storage.sql.exec('UPDATE avisos SET estado = ?, resposta = ?, versao = ? WHERE id = ?', e, txt(r, 300), v | 0, id).rowsWritten > 0 }; }
}
export default {
  async fetch(req, env) {
    const u = new URL(req.url), p = u.pathname; if (!p.startsWith('/api/')) return env.ASSETS.fetch(req);
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
    const cx = env.AVISOS.get(env.AVISOS.idFromName('jogo')), m = p.match(/^\/api\/avisos\/([0-9a-f-]{36})$/);
    try {
      if (p === '/api/avisos' && req.method === 'POST') {
        const s = await req.text(); if (s.length > 6000) return resp({ erro: 'grande demais' }, 413);
        const a = JSON.parse(s); if (!a || typeof a !== 'object') return resp({ erro: 'aviso inválido' }, 400);
        const r = await cx.guarda(req.headers.get('CF-Connecting-IP') || '?', a); return r.erro ? resp({ erro: r.erro }, r.s) : resp(r);
      }
      if (m && req.method === 'GET') return resp(await cx.estado(m[1]));
      if (p === '/api/avisos' && req.method === 'GET') return await temChave(req) ? resp(await cx.lista(u.searchParams.has('todos'))) : resp({ erro: 'sem permissão' }, 403);
      if (m && req.method === 'POST') {
        if (!await temChave(req)) return resp({ erro: 'sem permissão' }, 403);
        const b = await req.json(); if (!['novo', 'resolvido', 'visto'].includes(b.estado)) return resp({ erro: 'estado inválido' }, 400);
        return resp(await cx.responde(m[1], b.estado, b.resposta, b.versao));
      }
    } catch (e) { return e instanceof SyntaxError ? resp({ erro: 'pedido inválido' }, 400) : resp({ erro: 'falha no servidor' }, 500); }
    return resp({ erro: 'não existe' }, 404);
  }
};
