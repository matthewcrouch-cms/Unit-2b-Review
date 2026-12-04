// Shared helpers for the Unit 2b Jeopardy pages (same Supabase project as the homework platform and hall pass).
const SUPABASE_URL = "https://hfanndrvacddqvrvgmqe.supabase.co";
const SUPABASE_KEY = "sb_publishable_VElC8kqy_TL2yWPz7O33iQ_vQQaifXQ";

async function rpc(fn, args = {}) {
  let r;
  try {
    r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${fn}`, { method: "POST",
      headers: { apikey: SUPABASE_KEY, Authorization: `Bearer ${SUPABASE_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify(args) });
  } catch (e) { const err = new Error("Can’t reach the game server. Check the internet connection."); err.offline = true; throw err; }
  const t = await r.text(); let j = null; try { j = t ? JSON.parse(t) : null; } catch (e) {}
  if (!r.ok) {
    const msg = (j && (j.message || j.hint)) || "Network problem. Try again.";
    const err = new Error(msg.replace(/^conflict:\s*/, "")); err.conflict = /^conflict:/.test(msg); throw err;
  }
  return j;
}
const store = {
  get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
  set(k, v) { try { localStorage.setItem(k, v); } catch (e) {} },
  del(k) { try { localStorage.removeItem(k); } catch (e) {} }
};
const sstore = {
  get(k) { try { return sessionStorage.getItem(k); } catch (e) { return null; } },
  set(k, v) { try { sessionStorage.setItem(k, v); } catch (e) {} },
  del(k) { try { sessionStorage.removeItem(k); } catch (e) {} }
};
// Build elements with textContent only: nothing from the server is ever treated as HTML.
const el = (t, p = {}, ...k) => { const e = document.createElement(t); for (const [a, v] of Object.entries(p)) { if (a === "style" || a.startsWith("data-") || a.startsWith("aria-")) e.setAttribute(a, v); else e[a] = v; } k.flat().forEach(c => c != null && c !== "" && c !== false && e.append(c)); return e; };
const lines = arr => (Array.isArray(arr) ? arr : []).map(s => el("p", {}, String(s)));
const fmtClock = ms => { const s = Math.max(0, Math.ceil(ms / 1000)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); };
// Board grid: categories across, point values down.
function boardGrid(board, used, openId, onPick) {
  const cols = board.length, rows = Math.max(...board.map(c => c.squares.length));
  const g = el("div", { className: "board", style: `grid-template-columns:repeat(${cols},minmax(0,1fr))`, role: "grid" });
  board.forEach(c => g.append(el("div", { className: "cat", role: "columnheader" }, c.name)));
  for (let r = 0; r < rows; r++) board.forEach(c => {
    const s = c.squares[r]; if (!s) { g.append(el("div")); return; }
    const isUsed = used.includes(s.id), isOpen = s.id === openId;
    const label = `${c.name}, ${s.pts}` + (isUsed ? ", already played" : "");
    if (onPick && !isUsed) g.append(el("button", { className: "tile" + (isOpen ? " open" : ""), onclick: () => onPick(s), "aria-label": label }, String(s.pts)));
    else g.append(el("div", { className: "tile" + (isUsed ? " used" : "") + (isOpen ? " open" : ""), "aria-label": label, role: "gridcell" }, isUsed ? "" : String(s.pts)));
  });
  return g;
}
function scoreRow(state, extra) {
  const wrap = el("div", { className: "scores" });
  (state.teams || []).forEach((t, i) => {
    const next = !state.ended && i === state.turn && !state.open;
    wrap.append(el("div", { className: "team" + (next ? " next" : "") },
      el("div", { className: "nm" }, t.name, next ? el("span", { className: "tag" }, "Up next") : ""),
      el("div", { className: "pts" }, String(t.score)),
      extra ? extra(t, i) : ""));
  });
  return wrap;
}
function finalView(state) {
  const ts = (state.teams || []).map((t, i) => ({ ...t, i })).sort((a, b) => b.score - a.score);
  const top = ts.length ? ts[0].score : 0, winners = ts.filter(t => t.score === top);
  return el("div", { className: "card final" },
    el("div", { className: "mut" }, "Final scores"),
    el("h2", {}, winners.length > 1 ? "It’s a tie!" : `${winners[0] ? winners[0].name : ""} wins!`),
    el("div", { className: "scores", style: "justify-content:center" },
      ts.map((t, k) => el("div", { className: "team" + (t.score === top ? " next" : ""), style: "flex:0 1 200px" },
        el("div", { className: "nm" }, `${k + 1}. ${t.name}`), el("div", { className: "pts" }, String(t.score))))));
}
