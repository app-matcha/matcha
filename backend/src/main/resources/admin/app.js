// Matcha admin: places, photos, dishes and curated lists. Plain modules served by the API; no build step.

const root = document.getElementById("root");
const WEEKDAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
const STATUSES = [["", "All"], ["draft", "Drafts"], ["live", "Live"], ["paused", "Paused"], ["closed", "Closed"]];
const STATUS_LABEL = { draft: "Draft", live: "Live", paused: "Paused", closed: "Closed", archived: "Archived" };
const NEEDS = [
  ["hero_photo", "Hero photo"], ["name", "Name"], ["address", "Address"], ["location", "Location"],
  ["area", "Inside a Lisbon area"], ["cuisine_tags", "A cuisine tag"], ["price_level", "Price level"], ["opening_hours", "Opening hours"],
];
const NEED_LABEL = Object.fromEntries(NEEDS);

let config = null;
let tagsCache = null;
let leaveGuard = null; // returns true when the current page has unsaved changes

// ---------- DOM ----------

function h(tag, attrs, ...children) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k.startsWith("on")) el.addEventListener(k.slice(2), v);
    else if (k === "class") el.className = v;
    else if (k === "value") el.value = v;
    else if (k === "checked") el.checked = !!v;
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, v);
  }
  for (const c of children.flat(Infinity)) {
    if (c == null || c === false) continue;
    el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
  return el;
}

const ICONS = {
  places: "M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21z M12 12.2a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  lists: "M9 6h11 M9 12h11 M9 18h11 M4.5 6h.01 M4.5 12h.01 M4.5 18h.01",
  back: "M15 18l-6-6 6-6",
  search: "M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z M20 20l-3.5-3.5",
  plus: "M12 5v14 M5 12h14",
  x: "M6 6l12 12 M18 6L6 18",
  trash: "M4 7h16 M10 11v6 M14 11v6 M6 7l1 13h10l1-13 M9 7V4h6v3",
  star: "M12 3.5l2.6 5.3 5.9.9-4.2 4.1 1 5.8-5.3-2.8-5.3 2.8 1-5.8L3.5 9.7l5.9-.9z",
  grip: "M9 6h.01 M15 6h.01 M9 12h.01 M15 12h.01 M9 18h.01 M15 18h.01",
  check: "M5 12.5l4.5 4.5L19 7.5",
  alert: "M12 8v5 M12 16.5h.01 M10.3 4.3L2.6 18a2 2 0 0 0 1.7 3h15.4a2 2 0 0 0 1.7-3L13.7 4.3a2 2 0 0 0-3.4 0z",
  image: "M4 5h16v14H4z M4 16l5-5 4 4 3-3 4 4 M15.5 9.5h.01",
  chevron: "M9 6l6 6-6 6",
  external: "M14 4h6v6 M20 4l-9 9 M18 14v6H4V6h6",
  logout: "M15 4h4v16h-4 M10 8l-4 4 4 4 M6 12h10",
};
function icon(name, cls = "i") {
  const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  svg.setAttribute("viewBox", "0 0 24 24");
  svg.setAttribute("class", cls);
  for (const d of ICONS[name].split(" M").map((p, i) => (i ? "M" + p : p))) {
    const path = document.createElementNS("http://www.w3.org/2000/svg", "path");
    path.setAttribute("d", d);
    svg.append(path);
  }
  return svg;
}

const badge = (status) => h("span", { class: `badge dot ${status}` }, STATUS_LABEL[status] || status);
const field = (label, input, hint) => h("label", { class: "field" }, h("span", {}, label), input, hint ? h("span", { class: "hint" }, hint) : null);
const card = (title, body, { end, help, pad = true } = {}) =>
  h("section", { class: "card" },
    title ? h("div", { class: "hd" }, h("h2", {}, title), end ? h("div", { class: "end" }, end) : null) : null,
    pad ? h("div", { class: "bd" }, help ? h("p", { class: "help", style: "margin:-8px 0 12px" }, help) : null, body) : body);
const spinner = () => h("div", { class: "loading" }, h("div", { class: "spinner" }));

function toast(text, error = false) {
  document.querySelectorAll(".toast").forEach((t) => t.remove());
  const t = h("div", { class: "toast" + (error ? " error" : "") }, text);
  document.body.append(t);
  setTimeout(() => t.remove(), error ? 6000 : 2400);
}

function modal({ title, body, confirm = "Confirm", danger = false, cancel = "Cancel" }) {
  return new Promise((resolve) => {
    const close = (v) => { scrim.remove(); document.removeEventListener("keydown", onKey); resolve(v); };
    const onKey = (e) => { if (e.key === "Escape") close(null); };
    const ok = h("button", { class: `btn ${danger ? "danger" : "primary"}`, onclick: () => close(true) }, confirm);
    const scrim = h("div", { class: "scrim", onmousedown: (e) => { if (e.target === scrim) close(null); } },
      h("div", { class: "modal", role: "dialog" },
        h("div", { class: "mh" }, h("h3", {}, title), h("button", { class: "btn plain icon", onclick: () => close(null) }, icon("x"))),
        h("div", { class: "mb" }, body),
        h("div", { class: "mf" }, h("button", { class: "btn", onclick: () => close(null) }, cancel), ok)));
    document.addEventListener("keydown", onKey);
    document.body.append(scrim);
    (scrim.querySelector("input") || ok).focus();
  });
}

// Reorders arr in place by dragging the elements that match selector; calls done() after a drop.
function sortable(container, selector, arr, done) {
  let from = null;
  container.querySelectorAll(selector).forEach((el, i) => {
    el.draggable = true;
    el.addEventListener("dragstart", (e) => {
      if (e.target.closest("input, textarea")) { e.preventDefault(); return; }
      from = i; el.classList.add("dragging"); e.dataTransfer.effectAllowed = "move";
    });
    el.addEventListener("dragend", () => { el.classList.remove("dragging"); from = null; });
    el.addEventListener("dragover", (e) => { if (from == null) return; e.preventDefault(); el.classList.add("over"); });
    el.addEventListener("dragleave", () => el.classList.remove("over"));
    el.addEventListener("drop", (e) => {
      el.classList.remove("over");
      if (from == null) return;
      e.preventDefault();
      if (from === i) return;
      const [moved] = arr.splice(from, 1);
      arr.splice(i, 0, moved);
      done();
    });
  });
}

// ---------- Session (Supabase email code) ----------

const SESSION_KEY = "matcha-admin-session";
const session = () => { try { return JSON.parse(localStorage.getItem(SESSION_KEY)); } catch { return null; } };
function saveSession(s) {
  if (!s) return localStorage.removeItem(SESSION_KEY);
  localStorage.setItem(SESSION_KEY, JSON.stringify({
    access_token: s.access_token, refresh_token: s.refresh_token,
    expires_at: s.expires_at || Math.floor(Date.now() / 1000) + (s.expires_in || 3600), email: s.user?.email || s.email,
  }));
}

async function auth(path, body) {
  const res = await fetch(`${config.supabase_url}/auth/v1/${path}`, {
    method: "POST", headers: { apikey: config.supabase_anon_key, "Content-Type": "application/json" }, body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.msg || data.error_description || data.message || `Sign-in failed (${res.status})`);
  return data;
}

async function accessToken() {
  const s = session();
  if (!s) return null;
  if (s.expires_at - 60 > Date.now() / 1000) return s.access_token;
  try {
    const fresh = await auth("token?grant_type=refresh_token", { refresh_token: s.refresh_token });
    saveSession(fresh);
    return fresh.access_token;
  } catch { saveSession(null); return null; }
}

// ---------- API ----------

class SignedOut extends Error {}

async function api(method, path, body) {
  const token = await accessToken();
  if (!token) { go("#/login"); throw new SignedOut(); }
  const headers = { Authorization: `Bearer ${token}` };
  let payload = body;
  if (body !== undefined && !(body instanceof FormData)) { headers["Content-Type"] = "application/json"; payload = JSON.stringify(body); }
  const res = await fetch(path, { method, headers, body: payload });
  if (res.status === 401) { saveSession(null); go("#/login"); throw new SignedOut(); }
  if (res.status === 204) return null;
  const data = await res.json().catch(() => null);
  if (!res.ok) {
    const err = new Error(data?.detail || data?.title || `Request failed (${res.status})`);
    Object.assign(err, { status: res.status, data });
    throw err;
  }
  return data;
}

const tags = async () => (tagsCache ??= await api("GET", "/v1/tags"));

async function uploadPhoto(file, restaurantId) {
  const form = new FormData();
  form.append("file", file);
  const q = restaurantId ? `?restaurant_id=${encodeURIComponent(restaurantId)}` : "";
  return (await api("POST", `/v1/admin/photos${q}`, form)).url;
}

function guard(fn) {
  return async (...args) => {
    try { return await fn(...args); } catch (e) { if (!(e instanceof SignedOut)) toast(e.message, true); }
  };
}

// ---------- Router and shell ----------

function go(hash) { if (location.hash !== hash) location.hash = hash; else route(); }

const routes = [
  [/^#\/login$/, loginPage, false],
  [/^#\/places$/, placesPage, true],
  [/^#\/places\/new$/, newPlacePage, true],
  [/^#\/places\/([0-9a-f-]{36})$/, placePage, true],
  [/^#\/lists$/, listsPage, true],
  [/^#\/lists\/new$/, () => listPage(null), true],
  [/^#\/lists\/([a-z0-9-]+)$/, listPage, true],
];

let lastHash = location.hash;
window.addEventListener("hashchange", async () => {
  if (location.hash === lastHash) return;
  if (leaveGuard?.()) {
    const leave = await modal({ title: "Leave without saving?", body: h("p", { style: "margin:0" }, "Your changes on this page will be lost."), confirm: "Leave page", danger: true });
    if (!leave) { history.replaceState(null, "", lastHash); return; }
  }
  route();
});
window.addEventListener("beforeunload", (e) => { if (leaveGuard?.()) { e.preventDefault(); e.returnValue = ""; } });

let main = null;
function shell(section) {
  const email = session()?.email || "";
  main = h("main");
  root.replaceChildren(h("div", { class: "shell" },
    h("aside", { class: "side" },
      h("div", { class: "brand" }, h("div", { class: "mark" }, "M"), h("div", {}, "Matcha", h("small", {}, "Content admin"))),
      h("a", { class: "nav" + (section === "places" ? " on" : ""), href: "#/places" }, icon("places"), "Places"),
      h("a", { class: "nav" + (section === "lists" ? " on" : ""), href: "#/lists" }, icon("lists"), "Lists"),
      h("div", { class: "grow" }),
      h("div", { class: "me" }, h("div", { class: "av" }, (email[0] || "?").toUpperCase()),
        h("div", { class: "who" }, h("b", {}, email), h("span", {}, "Admin")),
        h("button", { class: "btn plain icon", title: "Sign out", onclick: signOut }, icon("logout")))),
    main));
}

function render(...nodes) { main.replaceChildren(...nodes.flat().filter((n) => n instanceof Node)); }

async function route() {
  lastHash = location.hash || "#/places";
  leaveGuard = null;
  const hash = lastHash;
  if (!session() && hash !== "#/login") return go("#/login");
  for (const [re, page, inShell] of routes) {
    const m = hash.match(re);
    if (!m) continue;
    if (inShell) { shell(hash.split("/")[1]); render(spinner()); }
    try { await page(...m.slice(1)); } catch (e) {
      if (e instanceof SignedOut) return;
      render(h("div", { class: "page" }, card(null, e.status === 403 ? notAdmin() : h("div", { class: "empty" }, h("b", {}, "Something went wrong"), e.message))));
    }
    window.scrollTo(0, 0);
    return;
  }
  go("#/places");
}

function signOut() { leaveGuard = null; saveSession(null); go("#/login"); }

function notAdmin() {
  return h("div", { class: "empty" }, h("b", {}, "This account isn't an admin"),
    h("p", {}, `${session()?.email || "This account"} is signed in, but it isn't listed in MATCHA_ADMIN_EMAILS on the server.`),
    h("button", { class: "btn", onclick: signOut }, "Sign in with another email"));
}

// ---------- Sign in ----------

function loginPage() {
  const brand = h("div", { class: "brand", style: "padding:0" }, h("div", { class: "mark" }, "M"), h("div", {}, "Matcha", h("small", {}, "Content admin")));
  if (!config.supabase_anon_key) {
    root.replaceChildren(h("div", { class: "signin" }, h("div", { class: "card" }, brand, h("h1", {}, "Sign-in isn't set up"),
      h("p", { class: "muted", style: "margin:0" }, "Set SUPABASE_ANON_KEY on the server (the project's publishable key) and restart the API."))));
    return;
  }
  const email = h("input", { type: "email", placeholder: "you@example.com", autocomplete: "email", required: true });
  const emailField = field("Email", email);
  const code = h("input", { class: "code", inputmode: "numeric", autocomplete: "one-time-code", maxlength: 10 });
  const btn = h("button", { class: "btn primary block", type: "submit" }, "Continue with email");
  const title = h("h1", {}, "Sign in");
  const sub = h("p", { class: "muted", style: "margin:-8px 0 0" }, "We'll email you a code. Only admin accounts can sign in.");
  const codeStep = h("div", { class: "vstack", hidden: true }, field("Code", code),
    h("button", { type: "button", class: "linkbtn", style: "align-self:flex-start", onclick: () => location.reload() }, "Use a different email"));
  let sent = false;
  const form = h("form", { class: "vstack", onsubmit: guard(async (e) => {
    e.preventDefault();
    btn.disabled = true;
    try {
      if (!sent) {
        await auth("otp", { email: email.value.trim(), create_user: false });
        sent = true;
        emailField.hidden = true;
        title.textContent = "Check your email";
        sub.textContent = `Enter the code we sent to ${email.value.trim()}.`;
        codeStep.hidden = false;
        btn.textContent = "Sign in";
        code.focus();
      } else {
        saveSession(await auth("verify", { type: "email", email: email.value.trim(), token: code.value.trim() }));
        go("#/places");
      }
    } finally { btn.disabled = false; }
  }) }, emailField, codeStep, btn);
  root.replaceChildren(h("div", { class: "signin" }, h("div", { class: "card" }, brand, title, sub, form)));
  email.focus();
}

// ---------- Places index ----------

const placesState = { status: "", q: "", offset: 0 };
const PAGE = 50;

async function placesPage() {
  const body = h("tbody");
  const foot = h("div", { class: "foot" });
  const tabs = h("div", { class: "tabs" });
  const q = h("input", { type: "search", placeholder: "Search places by name", value: placesState.q });
  let counts = {};

  const drawTabs = () => tabs.replaceChildren(...STATUSES.map(([value, label]) =>
    h("button", { class: "tab" + (placesState.status === value ? " on" : ""), onclick: () => { placesState.status = value; placesState.offset = 0; drawTabs(); load(); } },
      label, counts[value] != null ? h("span", { class: "n" }, counts[value]) : null)));

  const load = guard(async () => {
    const p = new URLSearchParams({ limit: PAGE, offset: placesState.offset });
    if (placesState.q) p.set("q", placesState.q);
    if (placesState.status) p.set("status", placesState.status);
    const page = await api("GET", `/v1/admin/restaurants?${p}`);
    body.replaceChildren(...page.items.map((r) => h("tr", { onclick: () => go(`#/places/${r.id}`) },
      h("td", {}, h("div", { class: "cellname" },
        r.hero_photo_url ? h("img", { class: "thumb", src: r.hero_photo_url, loading: "lazy", alt: "" }) : h("div", { class: "thumb" }, icon("image")),
        h("div", { style: "min-width:0" }, h("b", {}, r.name), h("span", {}, r.area || "No area")))),
      h("td", {}, badge(r.status)),
      h("td", { class: "hide-sm" }, r.highlight ? h("span", { class: `badge ${r.highlight}` }, r.highlight === "hot" ? "Hot" : "New") : h("span", { class: "faint" }, "—")),
      h("td", { class: "hide-sm" }, r.status === "closed" ? h("span", { class: "faint" }, "—")
        : r.missing.length ? h("span", { class: "ready no", title: r.missing.map((m) => NEED_LABEL[m] || m).join(", ") }, h("span", { class: "pip" }),
          r.missing.length === 1 ? `Needs ${(NEED_LABEL[r.missing[0]] || r.missing[0]).toLowerCase()}` : `Needs ${r.missing.length} things`)
          : h("span", { class: "ready" }, h("span", { class: "pip" }), "Ready")))));
    if (!page.items.length) body.replaceChildren(h("tr", {}, h("td", { colspan: 4 }, h("div", { class: "empty" }, h("b", {}, "No places found"), placesState.q ? "Try another search." : "Nothing here yet."))));
    const start = page.total ? placesState.offset + 1 : 0;
    foot.replaceChildren(h("span", {}, `${start}–${placesState.offset + page.items.length} of ${page.total}`),
      h("div", { class: "row" },
        h("button", { class: "btn icon", title: "Previous", disabled: placesState.offset === 0, onclick: () => { placesState.offset = Math.max(0, placesState.offset - PAGE); load(); } }, icon("back")),
        h("button", { class: "btn icon", title: "Next", disabled: placesState.offset + PAGE >= page.total, onclick: () => { placesState.offset += PAGE; load(); } }, icon("chevron"))));
  });

  const loadCounts = guard(async () => {
    const n = {};
    await Promise.all(STATUSES.map(async ([value]) => {
      const p = new URLSearchParams({ limit: 1 });
      if (value) p.set("status", value);
      n[value] = (await api("GET", `/v1/admin/restaurants?${p}`)).total;
    }));
    counts = n;
    drawTabs();
  });

  let timer;
  q.addEventListener("input", () => { clearTimeout(timer); timer = setTimeout(() => { placesState.q = q.value.trim(); placesState.offset = 0; load(); }, 200); });
  drawTabs();
  render(h("div", { class: "page" },
    h("div", { class: "ph" }, h("h1", {}, "Places"), h("div", { class: "end" }, h("button", { class: "btn primary", onclick: () => go("#/places/new") }, "Add place"))),
    h("div", { class: "card" }, tabs,
      h("div", { class: "toolbar" }, h("div", { class: "searchbox" }, icon("search"), q)),
      h("table", { class: "idx" }, h("thead", {}, h("tr", {}, h("th", {}, "Place"), h("th", {}, "Status"), h("th", { class: "hide-sm" }, "Deck"), h("th", { class: "hide-sm" }, "To publish"))), body),
      foot)));
  await Promise.all([load(), loadCounts()]);
}

// ---------- New place ----------

function newPlacePage() {
  const name = h("input", { required: true, placeholder: "Taberna da Rua das Flores" });
  const lat = h("input", { inputmode: "decimal" });
  const lng = h("input", { inputmode: "decimal" });
  const coords = h("input", { placeholder: "38.7104, -9.1428" });
  coords.addEventListener("input", () => {
    const m = coords.value.match(/(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)/);
    if (m) { lat.value = m[1]; lng.value = m[2]; }
  });
  const save = h("button", { class: "btn primary", type: "submit" }, "Create draft");
  const form = h("form", { onsubmit: guard(async (e) => {
    e.preventDefault();
    save.disabled = true;
    try {
      const loc = lat.value && lng.value ? { lat: Number(lat.value), lng: Number(lng.value) } : null;
      const place = await api("POST", "/v1/admin/restaurants", { name: name.value, location: loc });
      toast("Draft created");
      go(`#/places/${place.id}`);
    } finally { save.disabled = false; }
  }) },
  card(null, h("div", { class: "vstack" }, field("Name", name),
    field("Coordinates", coords, "Paste from Google Maps: right-click the place and click the numbers at the top."),
    h("div", { class: "grid2" }, field("Latitude", lat), field("Longitude", lng)))),
  h("div", { class: "row", style: "justify-content:flex-end;margin-top:16px" }, h("a", { class: "btn", href: "#/places" }, "Cancel"), save));
  render(h("div", { class: "page", style: "max-width:640px" },
    h("div", { class: "ph" }, h("a", { class: "back", href: "#/places" }, icon("back")), h("h1", {}, "Add place")),
    h("p", { class: "sub" }, "New places start as drafts. Add photos, tags, price and hours, then publish."), form));
  name.focus();
}

// ---------- Place editor ----------

async function placePage(id) {
  const [place, allTags] = await Promise.all([api("GET", `/v1/admin/restaurants/${id}`), tags()]);
  drawPlace(place, allTags);
}

const pad2 = (n) => String(n).padStart(2, "0");
const toTime = (min) => `${pad2(Math.floor(min / 60) % 24)}:${pad2(min % 60)}`;
const fromTime = (text) => { const [a, b] = text.split(":").map(Number); return a * 60 + (b || 0); };

function placeForm(place) {
  return {
    name: place.name ?? "", address: place.address ?? "", phone: place.phone ?? "", website: place.website ?? "",
    lat: place.location?.lat ?? "", lng: place.location?.lng ?? "",
    price_level: place.price_level ?? null, price_range: place.price_range ?? "", menu_url: place.menu_url ?? "", booking_url: place.booking_url ?? "",
    media: [place.hero_photo_url, ...place.photos].filter(Boolean),
    menu_photos: [...place.menu_photos],
    dishes: place.dishes.map((d) => ({ name: d.name, price: d.price_cents != null ? (d.price_cents / 100).toFixed(2) : "", photo_url: d.photo_url ?? null })),
    tags: [...place.tags],
    hours: WEEKDAYS.map((_, i) => place.hours.filter((x) => x.weekday === i + 1).sort((a, b) => a.opens_minute - b.opens_minute)
      .map((x) => ({ opens: toTime(x.opens_minute), closes: toTime(x.closes_minute) }))),
    highlight: place.highlight ?? null,
  };
}

function toInput(f) {
  const hasLoc = String(f.lat).trim() !== "" && String(f.lng).trim() !== "";
  return {
    name: f.name, address: f.address, phone: f.phone, website: f.website,
    location: hasLoc ? { lat: Number(f.lat), lng: Number(f.lng) } : null,
    price_level: f.price_level, price_range: f.price_range, menu_url: f.menu_url, booking_url: f.booking_url,
    hero_photo_url: f.media[0] ?? null, photos: f.media.slice(1), menu_photos: f.menu_photos,
    dishes: f.dishes.filter((d) => d.name.trim()).map((d) => ({
      name: d.name, photo_url: d.photo_url, price_cents: d.price.trim() === "" ? null : Math.round(Number(d.price.replace(",", ".")) * 100),
    })),
    tags: f.tags,
    hours: f.hours.flatMap((ranges, i) => ranges.filter((r) => r.opens && r.closes).map((r) => {
      let closes = fromTime(r.closes);
      if (closes === 0) closes = 1440;
      return { weekday: i + 1, opens_minute: fromTime(r.opens), closes_minute: closes };
    })),
    highlight: f.highlight,
  };
}

function mediaGrid(list, { restaurantId, numbered, onChange, emptyText }) {
  const wrap = h("div");
  const draw = () => {
    const file = h("input", { type: "file", accept: "image/jpeg,image/png,image/webp,image/heic", multiple: true, hidden: true });
    const drop = h("div", { class: "drop", onclick: () => file.click() },
      h("span", { class: "btn sm" }, "Upload"), h("span", { class: "small" }, list.length ? "or drop" : emptyText || "or drop images here"));
    const upload = guard(async (files) => {
      if (!files.length) return;
      wrap.classList.add("uploading");
      try { for (const f of files) list.push(await uploadPhoto(f, restaurantId)); } finally { wrap.classList.remove("uploading"); }
      onChange(); draw();
    });
    file.addEventListener("change", () => upload([...file.files]));
    drop.addEventListener("dragover", (e) => { if (e.dataTransfer.types.includes("Files")) { e.preventDefault(); drop.classList.add("over"); } });
    drop.addEventListener("dragleave", () => drop.classList.remove("over"));
    drop.addEventListener("drop", (e) => { if (!e.dataTransfer.files.length) return; e.preventDefault(); drop.classList.remove("over"); upload([...e.dataTransfer.files]); });
    const grid = h("div", { class: "media" + (list.length ? "" : " empty-media") },
      list.map((url, i) => h("div", { class: "tile" },
        h("img", { src: url, loading: "lazy", alt: "" }),
        numbered ? h("span", { class: "tag" }, i === 0 ? "1 · Hero" : String(i + 1)) : null,
        h("div", { class: "ov" },
          numbered && i > 0 ? h("button", { title: "Make hero photo", onclick: () => { list.unshift(list.splice(i, 1)[0]); onChange(); draw(); } }, icon("star")) : null,
          h("button", { title: "Open full size", onclick: () => window.open(url, "_blank", "noopener") }, icon("external")),
          h("button", { class: "red", title: "Remove", onclick: () => { list.splice(i, 1); onChange(); draw(); } }, icon("trash"))))),
      drop, file);
    sortable(grid, ".tile", list, () => { onChange(); draw(); });
    wrap.replaceChildren(grid);
  };
  draw();
  return wrap;
}

function tagPicker(allTags, selected, onChange) {
  const byKind = {};
  allTags.forEach((t) => (byKind[t.kind] ??= []).push(t));
  const label = Object.fromEntries(allTags.map((t) => [t.slug, t.label]));
  const input = h("input", { placeholder: "Search tags" });
  const pop = h("div", { class: "pop", hidden: true });
  const tokens = h("div", { class: "tokens" });
  const drawTokens = () => tokens.replaceChildren(...selected.map((slug, i) => h("span", { class: "token" }, label[slug] || slug,
    h("button", { type: "button", title: "Remove", onclick: () => { selected.splice(i, 1); onChange(); drawTokens(); drawPop(); } }, icon("x")))));
  const drawPop = () => {
    const q = input.value.trim().toLowerCase();
    const rows = Object.entries(byKind).flatMap(([kind, list]) => {
      const hits = list.filter((t) => !q || t.label.toLowerCase().includes(q) || t.slug.includes(q));
      return hits.length ? [h("div", { class: "grp" }, kind), ...hits.map((t) => h("button", { class: "o", type: "button", onmousedown: (e) => e.preventDefault(), onclick: () => {
        const at = selected.indexOf(t.slug);
        at >= 0 ? selected.splice(at, 1) : selected.push(t.slug);
        onChange(); drawTokens(); drawPop();
      } }, h("span", { class: "ck" }, selected.includes(t.slug) ? icon("check") : null), t.label))] : [];
    });
    pop.replaceChildren(...(rows.length ? rows : [h("div", { class: "none" }, "No tags match")]));
  };
  input.addEventListener("focus", () => { drawPop(); pop.hidden = false; });
  input.addEventListener("blur", () => setTimeout(() => (pop.hidden = true), 120));
  input.addEventListener("input", drawPop);
  drawTokens();
  return h("div", { class: "vstack", style: "gap:8px" }, h("div", { class: "combo" }, input, pop), tokens);
}

function hoursEditor(hours, onChange) {
  const wrap = h("div");
  const draw = () => wrap.replaceChildren(...WEEKDAYS.map((day, i) => {
    const ranges = hours[i];
    const time = (r, key) => h("input", { type: "time", value: r[key], oninput: (e) => { r[key] = e.target.value; onChange(); } });
    return h("div", { class: "day" },
      h("label", {}, h("input", { type: "checkbox", checked: ranges.length > 0, onchange: (e) => {
        hours[i] = e.target.checked ? [{ opens: "12:00", closes: "23:00" }] : [];
        onChange(); draw();
      } }), day),
      h("div", { class: "ranges" }, ranges.length ? ranges.map((r, k) => h("div", { class: "range" }, time(r, "opens"), h("span", { class: "to" }, "–"), time(r, "closes"),
        ranges.length > 1 ? h("button", { class: "btn plain icon", title: "Remove these hours", onclick: () => { ranges.splice(k, 1); onChange(); draw(); } }, icon("x")) : null,
        k === ranges.length - 1 ? h("button", { class: "linkbtn", onclick: () => { ranges.push({ opens: "19:00", closes: "23:00" }); onChange(); draw(); } }, "Add hours") : null))
        : h("div", { class: "dayclosed" }, "Closed")));
  }));
  draw();
  const copy = h("button", { class: "btn plain sm", onclick: () => {
    const first = hours.find((r) => r.length) || [];
    for (let i = 0; i < 7; i++) hours[i] = first.map((r) => ({ ...r }));
    onChange(); draw();
  } }, "Copy to all days");
  return { el: wrap, copy };
}

function dishesEditor(dishes, restaurantId, onChange) {
  const wrap = h("div", { class: "rows" });
  const draw = (focusLast = false) => {
    const rows = dishes.map((d, i) => {
      const file = h("input", { type: "file", accept: "image/*", hidden: true, onchange: guard(async (e) => {
        if (!e.target.files[0]) return;
        d.photo_url = await uploadPhoto(e.target.files[0], restaurantId);
        onChange(); draw();
      }) });
      return h("div", { class: "r dish" },
        h("span", { class: "grip", title: "Drag to reorder" }, icon("grip")),
        h("div", { class: "pic" + (d.photo_url ? " has" : ""), title: d.photo_url ? "Replace photo" : "Add photo", onclick: () => file.click() },
          d.photo_url ? h("img", { src: d.photo_url, alt: "" }) : icon("image"), file),
        h("input", { class: "dname", value: d.name, placeholder: "Dish name", oninput: (e) => { d.name = e.target.value; onChange(); } }),
        h("div", { class: "prefix price" }, h("b", {}, "€"), h("input", { value: d.price, placeholder: "0.00", inputmode: "decimal", oninput: (e) => { d.price = e.target.value; onChange(); } })),
        h("button", { class: "btn plain icon red", title: "Remove dish", onclick: () => { dishes.splice(i, 1); onChange(); draw(); } }, icon("trash")));
    });
    wrap.replaceChildren(...(rows.length ? rows : [h("div", { class: "r muted" }, "No dishes yet. Add the ones people should order.")]),
      h("div", { class: "addrow" }, h("button", { class: "linkbtn", onclick: () => { dishes.push({ name: "", price: "", photo_url: null }); onChange(); draw(true); } }, "+ Add dish")));
    sortable(wrap, ".dish", dishes, () => { onChange(); draw(); });
    if (focusLast) [...wrap.querySelectorAll(".dname")].pop()?.focus();
  };
  draw();
  return wrap;
}

function seg(options, get, set) {
  const el = h("div", { class: "seg" });
  const draw = () => el.replaceChildren(...options.map(([v, l]) => h("button", { type: "button", class: get() === v ? "on" : "", onclick: () => { set(v); draw(); } }, l)));
  draw();
  return el;
}

function drawPlace(place, allTags) {
  const id = place.id;
  const f = placeForm(place);
  const initial = JSON.stringify(toInput(f));
  const dirty = () => JSON.stringify(toInput(f)) !== initial;
  const savebar = h("div", { class: "savebar", hidden: true });
  const publishBtn = h("button", { class: "btn primary block" });
  const missing = new Set(place.missing);
  const changed = () => {
    savebar.hidden = !dirty();
    publishBtn.textContent = dirty() ? "Save and publish" : "Publish";
    publishBtn.disabled = missing.size > 0 && !dirty();
  };
  leaveGuard = dirty;

  const save = guard(async () => {
    const updated = await api("PUT", `/v1/admin/restaurants/${id}`, toInput(f));
    toast("Saved");
    drawPlace(updated, allTags);
  });
  savebar.append(icon("alert"), "Unsaved changes", h("div", { class: "end" },
    h("button", { class: "btn ghost", onclick: () => drawPlace(place, allTags) }, "Discard"),
    h("button", { class: "btn light", onclick: save }, "Save")));

  const bind = (key, attrs = {}) => h("input", { value: f[key], ...attrs, oninput: (e) => { f[key] = e.target.value; changed(); } });

  const action = (path, done, body) => guard(async () => {
    if (dirty()) await api("PUT", `/v1/admin/restaurants/${id}`, toInput(f));
    try {
      const updated = await api("POST", `/v1/admin/restaurants/${id}/${path}`, body);
      toast(done);
      drawPlace(updated, allTags);
    } catch (e) {
      if (e.data?.missing) {
        drawPlace(await api("GET", `/v1/admin/restaurants/${id}`), allTags);
        throw new Error("Saved, but it can't be published yet: it still needs " + e.data.missing.map((m) => (NEED_LABEL[m] || m).toLowerCase()).join(", "));
      }
      throw e;
    }
  });
  publishBtn.addEventListener("click", action("publish", "Published"));

  const closePlace = guard(async () => {
    const reason = h("input", { placeholder: "Closed for good" });
    const ok = await modal({ title: `Close ${place.name}?`, confirm: "Close place", danger: true, body: [
      h("p", { style: "margin:0" }, "It leaves the app and every list. You can't reopen a closed place here."), field("Reason (optional)", reason)] });
    if (ok) await action("close", "Place closed", { reason: reason.value.trim() || null })();
  });
  const pausePlace = guard(async () => {
    if (await modal({ title: "Pause this place?", confirm: "Pause", body: h("p", { style: "margin:0" }, "It's hidden from the app until you publish it again.") })) await action("pause", "Place paused")();
  });

  const statusCard = card("Status", h("div", { class: "vstack" },
    h("div", { class: "row" }, badge(place.status), place.status_reason ? h("span", { class: "muted small" }, place.status_reason.replaceAll("_", " ")) : null),
    place.status === "closed" ? h("p", { class: "help", style: "margin:0" }, "Closed places stay out of the app.") : [
      place.status !== "live" ? [
        h("span", { class: "small muted" }, missing.size ? `${missing.size} of ${NEEDS.length} still needed to publish` : "Everything needed to publish is here"),
        h("ul", { class: "checklist" }, NEEDS.map(([key, label]) => h("li", { class: missing.has(key) ? "no" : "ok" }, h("span", { class: "c" }, missing.has(key) ? null : icon("check")), label))),
        publishBtn,
      ] : h("button", { class: "btn block", onclick: pausePlace }, "Pause"),
    ]));
  changed();

  const hours = hoursEditor(f.hours, changed);

  render(savebar, h("div", { class: "page wide" },
    h("div", { class: "ph" }, h("a", { class: "back", href: "#/places", title: "Places" }, icon("back")), h("h1", {}, place.name), badge(place.status),
      h("div", { class: "end" }, place.status !== "closed" ? h("button", { class: "btn plain red", onclick: closePlace }, "Close place") : null)),
    h("div", { class: "layout" },
      h("div", { class: "main" },
        card(null, h("div", { class: "vstack" },
          field("Name", bind("name")),
          field("Address", bind("address", { placeholder: "Rua das Flores 1, 1200-192 Lisboa" })),
          h("div", { class: "grid2" }, field("Phone", bind("phone", { placeholder: "+351 …" })), field("Website", bind("website", { placeholder: "https://" }))),
          h("div", { class: "grid2" }, field("Menu link", bind("menu_url", { placeholder: "https://" })),
            field("Booking link", bind("booking_url", { placeholder: "TheFork, website, Instagram or tel:" }), place.booking_provider ? `Books through ${place.booking_provider}` : null)))),
        card("Photos", mediaGrid(f.media, { restaurantId: id, numbered: true, onChange: changed, emptyText: "A hero photo is needed to publish" }),
          { help: "Drag to reorder. The first photo is the hero; lists pick photos by these numbers." }),
        card("Dishes", dishesEditor(f.dishes, id, changed), { pad: false, end: h("span", { class: "small muted" }, "Drag to reorder") }),
        card("Menu photos", mediaGrid(f.menu_photos, { restaurantId: id, numbered: false, onChange: changed })),
        card("Opening hours", hours.el, { end: hours.copy, help: "Closing after midnight is fine, such as 19:00 – 02:00." })),
      h("div", { class: "aside" },
        statusCard,
        card("Deck priority", h("div", { class: "vstack" },
          seg([[null, "Normal"], ["hot", "Hot"], ["new", "New"]], () => f.highlight, (v) => { f.highlight = v; changed(); }),
          h("p", { class: "help", style: "margin:0" }, "New users see hot and new places first. The app never shows the mark."))),
        card("Price and tags", h("div", { class: "vstack" },
          h("div", { class: "field" }, h("span", {}, "Price level"),
            seg([[1, "€"], [2, "€€"], [3, "€€€"], [4, "€€€€"]], () => f.price_level, (v) => { f.price_level = f.price_level === v ? null : v; changed(); })),
          field("Price per person", bind("price_range", { placeholder: "€15–20 or €50+" })),
          h("div", { class: "field" }, h("span", {}, "Tags"), tagPicker(allTags, f.tags, changed)))),
        card("Location", h("div", { class: "vstack" },
          h("div", { class: "grid2" }, field("Latitude", bind("lat", { inputmode: "decimal" })), field("Longitude", bind("lng", { inputmode: "decimal" }))),
          h("dl", { class: "meta" }, h("dt", {}, "Area"), h("dd", {}, place.area_name || "Outside every area"),
            place.location ? [h("dt", {}, "Map"), h("dd", {}, h("a", { href: `https://maps.google.com/?q=${place.location.lat},${place.location.lng}`, target: "_blank", rel: "noopener" }, "Google Maps"))] : null))),
        card("Details", h("dl", { class: "meta" },
          h("dt", {}, "Slug"), h("dd", {}, place.slug),
          h("dt", {}, "Source"), h("dd", {}, place.source || "—"),
          place.published_at ? [h("dt", {}, "First published"), h("dd", {}, new Date(place.published_at).toLocaleDateString())] : null,
          place.verified_at ? [h("dt", {}, "Last verified"), h("dd", {}, new Date(place.verified_at).toLocaleDateString())] : null))))));
}

// ---------- Lists index ----------

async function listsPage() {
  const lists = await api("GET", "/v1/admin/lists");
  const dates = (l) => (l.starts_at || l.ends_at ? `${l.starts_at || "now"} → ${l.ends_at || "no end"}` : null);
  render(h("div", { class: "page" },
    h("div", { class: "ph" }, h("h1", {}, "Lists"), h("div", { class: "end" }, h("button", { class: "btn primary", onclick: () => go("#/lists/new") }, "Create list"))),
    h("div", { class: "card" },
      lists.length ? h("table", { class: "idx" },
        h("thead", {}, h("tr", {}, h("th", {}, "List"), h("th", {}, "Status"), h("th", { class: "hide-sm" }, "Places"), h("th", { class: "hide-sm" }, "Shown"), h("th", { class: "hide-sm" }, "To go live"))),
        h("tbody", {}, lists.map((l) => h("tr", { onclick: () => go(`#/lists/${l.slug}`) },
          h("td", {}, h("div", { class: "cellname" },
            l.cover_photo_url ? h("img", { class: "thumb wide", src: l.cover_photo_url, loading: "lazy", alt: "" }) : h("div", { class: "thumb wide" }, icon("image")),
            h("div", { style: "min-width:0" }, h("b", {}, l.title), h("span", {}, `${l.kind === "ranked" ? "Ranked" : "Tagged"}${l.featured ? " · Featured" : ""}`)))),
          h("td", {}, badge(l.status)),
          h("td", { class: "hide-sm" }, l.place_count),
          h("td", { class: "hide-sm" }, dates(l) || h("span", { class: "faint" }, "Always")),
          h("td", { class: "hide-sm" }, l.issues.length
            ? h("span", { class: "ready no", title: l.issues.join("\n") }, h("span", { class: "pip" }), `${l.issues.length} to fix`)
            : h("span", { class: "ready" }, h("span", { class: "pip" }), "Ready"))))))
        : h("div", { class: "empty" }, h("b", {}, "No lists yet"), "Lists are the editorial cards in Explore."))));
}

// ---------- List editor ----------

async function listPage(slug) {
  const list = slug ? await api("GET", `/v1/admin/lists/${slug}`) : {
    slug: "", city: "lisbon", kind: "ranked", status: "draft", title: "", lede: "", closing: "", cover: null,
    starts_at: null, ends_at: null, badge: null, featured: false, position: 0, issues: [], places: [], checked: null,
  };
  drawList(list, !slug);
}

function listForm(list) {
  return {
    slug: list.slug, city: list.city, kind: list.kind, status: list.status, checked: list.checked ?? "", title: list.title,
    lede: list.lede ?? "", closing: list.closing ?? "", cover: list.cover ?? null, starts_at: list.starts_at ?? "", ends_at: list.ends_at ?? "",
    badge: list.badge ?? "", featured: list.featured, position: list.position,
    places: list.places.map((p) => ({ ...p, photos: [...p.photos], tag: p.tag ?? "", order: p.order ?? "" })),
  };
}

const listInput = (f) => ({
  slug: f.slug.trim(), city: f.city.trim(), kind: f.kind, status: f.status, checked: f.checked || null, title: f.title, lede: f.lede, closing: f.closing,
  cover: f.cover, starts_at: f.starts_at || null, ends_at: f.ends_at || null, badge: f.badge.trim() || null, featured: f.featured, position: Number(f.position || 0),
  places: f.places.map((p) => ({ restaurant: p.restaurant, place_id: p.place_id, name: p.name, tag: p.tag || null, layout: p.layout, blurb: p.blurb, order: p.order || null, photos: p.photos })),
});

function drawList(list, isNew) {
  const f = listForm(list);
  const initial = JSON.stringify(listInput(f));
  const dirty = () => JSON.stringify(listInput(f)) !== initial;
  const savebar = h("div", { class: "savebar", hidden: true });
  const changed = () => { savebar.hidden = !dirty(); };
  leaveGuard = dirty;
  // Places with something to fix start open.
  const open = new Set(f.places.filter((p, i) => list.issues.some((t) => t.startsWith(`${i + 1}. `))).map((p) => p.restaurant));

  const save = guard(async () => {
    if (!f.slug.trim()) throw new Error("Add a URL slug, such as old-school-lisbon");
    const saved = await api("PUT", `/v1/admin/lists/${encodeURIComponent(f.slug.trim())}`, listInput(f));
    if (f.status === "live" && saved.status !== "live") toast(`Saved as a draft: fix ${saved.issues.length} thing${saved.issues.length === 1 ? "" : "s"} before it can go live`, true);
    else toast("Saved");
    if (isNew) { history.replaceState(null, "", `#/lists/${f.slug.trim()}`); lastHash = location.hash; }
    drawList(saved.list, false);
  });
  savebar.append(icon("alert"), "Unsaved changes", h("div", { class: "end" },
    h("button", { class: "btn ghost", onclick: () => drawList(list, isNew) }, "Discard"),
    h("button", { class: "btn light", onclick: save }, "Save")));

  let slugTouched = false;
  const slugify = (t) => t.normalize("NFKD").replace(/\p{M}/gu, "").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
  const slugIn = h("input", { value: f.slug, disabled: !isNew, placeholder: "old-school-lisbon", oninput: (e) => { slugTouched = true; f.slug = e.target.value; changed(); } });
  const bind = (key, attrs = {}, tag = "input") => {
    const el = h(tag, { ...attrs, oninput: (e) => {
      f[key] = e.target.value;
      if (key === "title" && isNew && !slugTouched) { f.slug = slugify(f.title); slugIn.value = f.slug; }
      changed();
    } });
    el.value = f[key] ?? "";
    return el;
  };

  const remove = guard(async () => {
    if (!(await modal({ title: `Delete ${list.title}?`, danger: true, confirm: "Delete list",
      body: h("p", { style: "margin:0" }, "This can't be undone. To take it out of the app but keep it, set its status to Archived.") }))) return;
    await api("DELETE", `/v1/admin/lists/${list.slug}`);
    leaveGuard = null;
    toast("List deleted");
    go("#/lists");
  });

  const placesBox = h("div", { class: "rows" });
  const coverBox = h("div");
  const placesTitle = h("h2", {});
  const drawCover = () => {
    const [ref, n] = (f.cover || "").split("/");
    const url = f.places.find((x) => x.restaurant === ref)?.photo_urls[Number(n) - 1];
    coverBox.replaceChildren(url ? h("div", { class: "cover", style: `background-image:url("${encodeURI(url)}")` })
      : h("div", { class: "cover small" }, "No cover yet. Open a place below, hover a photo and click “Set cover”."));
  };
  const drawPlaces = () => {
    placesTitle.textContent = `Places · ${f.places.length}`;
    const need = (p) => (p.layout === "pair" ? 2 : 1);
    const items = f.places.map((p, i) => {
      const isOpen = open.has(p.restaurant);
      const incomplete = p.photos.length < need(p) || !p.blurb.trim() || (f.kind === "tagged" && !p.tag.trim());
      const first = p.photo_urls[(p.photos[0] || 1) - 1];
      const header = h("div", { class: "r", onclick: (e) => { if (e.target.closest("button")) return; isOpen ? open.delete(p.restaurant) : open.add(p.restaurant); drawPlaces(); } },
        h("span", { class: "grip", title: "Drag to reorder" }, icon("grip")),
        h("span", { class: "no" }, i + 1),
        first ? h("img", { class: "thumb", src: first, alt: "" }) : h("div", { class: "thumb" }, icon("image")),
        h("div", { class: "nm" }, h("b", {}, p.name),
          h("span", {}, [f.kind === "tagged" ? p.tag || "No tag" : null, `${{ lead: "Lead", inset: "Inset", pair: "Pair" }[p.layout]} · ${p.photos.length} of ${need(p)} photo${need(p) > 1 ? "s" : ""}`].filter(Boolean).join(" · "))),
        !p.restaurant_id ? h("span", { class: "badge bad" }, "Not in catalog") : p.restaurant_status !== "live" ? badge(p.restaurant_status) : null,
        incomplete ? h("span", { class: "badge draft" }, "Incomplete") : null,
        h("button", { class: "btn plain icon red", title: "Remove from list", onclick: () => { f.places.splice(i, 1); changed(); drawPlaces(); drawCover(); } }, icon("trash")),
        icon("chevron", "i chev"));
      const text = h("textarea", { placeholder: "Why it's on the list.", oninput: (e) => { p.blurb = e.target.value; changed(); } });
      text.value = p.blurb;
      const order = h("input", { value: p.order, placeholder: "Bife à Trindade", oninput: (e) => { p.order = e.target.value; changed(); } });
      const editor = isOpen ? h("div", { class: "ed" },
        h("div", { class: "grid2" },
          field("Name shown", h("input", { value: p.name, oninput: (e) => { p.name = e.target.value; changed(); } })),
          f.kind === "tagged" ? field("Tag", h("input", { value: p.tag, placeholder: "Date night", oninput: (e) => { p.tag = e.target.value; changed(); } })) : field("What to order", order)),
        f.kind === "tagged" ? field("What to order", order) : null,
        field("Text", text),
        h("div", { class: "field" }, h("span", {}, "Layout"), h("div", { style: "max-width:380px" },
          seg([["lead", "Lead · 1 big"], ["inset", "Inset · 1 small"], ["pair", "Pair · 2"]], () => p.layout, (v) => { p.layout = v; changed(); drawPlaces(); }))),
        h("div", { class: "field" }, h("span", {}, `Photos · pick ${need(p)}, in order`),
          p.photo_urls.length ? h("div", { class: "pick" }, p.photo_urls.map((url, n) => {
            const number = n + 1;
            const at = p.photos.indexOf(number);
            const isCover = f.cover === `${p.restaurant}/${number}`;
            return h("div", { class: "p" + (at >= 0 ? " on" : ""), title: at >= 0 ? "Click to remove" : "Click to use", onclick: (e) => {
              if (e.target.closest(".cv")) return;
              at >= 0 ? p.photos.splice(at, 1) : p.photos.push(number);
              changed(); drawPlaces();
            } }, h("img", { src: url, loading: "lazy", alt: "" }), h("span", { class: "k" }, number),
            h("span", { class: "sel" }, at >= 0 ? at + 1 : ""),
            h("button", { class: "cv" + (isCover ? " is" : ""), onclick: () => { f.cover = isCover ? null : `${p.restaurant}/${number}`; changed(); drawPlaces(); drawCover(); } }, isCover ? "Cover" : "Set cover"));
          })) : h("span", { class: "hint" }, p.restaurant_id ? ["This place has no photos yet. ", h("a", { href: `#/places/${p.restaurant_id}` }, "Add them on its page")] : "Not in the catalog, so there are no photos to pick.")),
        p.restaurant_id ? h("a", { href: `#/places/${p.restaurant_id}`, class: "small" }, "Edit place →") : null) : null;
      return h("div", { class: "li" + (isOpen ? " open" : "") }, header, editor);
    });
    placesBox.replaceChildren(...(items.length ? items : [h("div", { class: "r muted" }, "No places yet. Search below to add the first one.")]), addPlace());
    sortable(placesBox, ".li", f.places, () => { changed(); drawPlaces(); });
  };

  const addPlace = () => {
    const q = h("input", { placeholder: "Add a place" });
    const pop = h("div", { class: "pop", hidden: true });
    let timer;
    q.addEventListener("input", () => {
      clearTimeout(timer);
      timer = setTimeout(guard(async () => {
        if (!q.value.trim()) { pop.hidden = true; return; }
        const page = await api("GET", `/v1/admin/restaurants?limit=8&q=${encodeURIComponent(q.value.trim())}`);
        pop.hidden = false;
        pop.replaceChildren(...(page.items.length ? page.items.map((r) => h("button", { class: "o", onmousedown: (e) => e.preventDefault(), onclick: guard(async () => {
          if (f.places.some((p) => p.restaurant === r.slug)) { toast(`${r.name} is already on the list`, true); return; }
          const full = await api("GET", `/v1/admin/restaurants/${r.id}`);
          f.places.push({ restaurant: r.slug, place_id: r.source === "google" ? r.external_id : null, name: r.name, tag: "", layout: "lead", blurb: "", order: "",
            photos: full.hero_photo_url ? [1] : [], restaurant_id: r.id, restaurant_status: r.status, photo_urls: [full.hero_photo_url, ...full.photos].filter(Boolean) });
          open.add(r.slug);
          q.value = ""; pop.hidden = true;
          changed(); drawPlaces();
        }) }, r.hero_photo_url ? h("img", { class: "thumb", style: "width:28px;height:28px", src: r.hero_photo_url, alt: "" }) : h("div", { class: "thumb", style: "width:28px;height:28px" }),
        h("span", { style: "flex:1" }, r.name, h("span", { class: "faint" }, r.area ? ` · ${r.area}` : "")), badge(r.status))) : [h("div", { class: "none" }, "No places match")]));
      }), 200);
    });
    q.addEventListener("blur", () => setTimeout(() => (pop.hidden = true), 150));
    return h("div", { class: "addrow" }, h("div", { class: "combo" }, h("div", { class: "searchbox" }, icon("search"), q), pop));
  };

  drawPlaces();
  drawCover();

  const statusSelect = h("select", { onchange: (e) => { f.status = e.target.value; changed(); } },
    ["draft", "live", "archived"].map((s) => h("option", { value: s, selected: f.status === s ? true : null }, STATUS_LABEL[s])));
  const issues = list.issues;
  const statusCard = card("Status", h("div", { class: "vstack" }, statusSelect,
    isNew ? h("p", { class: "help", style: "margin:0" }, "A list goes live only when nothing stops it.")
      : issues.length ? h("div", { class: "vstack", style: "gap:8px" }, h("span", { class: "small muted" }, `Fix ${issues.length === 1 ? "this" : `these ${issues.length}`} before it can go live:`),
        h("ul", { class: "issues" }, issues.map((t) => h("li", {}, icon("alert"), h("span", {}, t)))))
        : h("div", { class: "banner ok" }, icon("check"), h("span", {}, list.status === "live" ? "Live in the app." : "Ready. Set the status to Live and save."))));

  render(savebar, h("div", { class: "page wide" },
    h("div", { class: "ph" }, h("a", { class: "back", href: "#/lists", title: "Lists" }, icon("back")), h("h1", {}, isNew ? "Create list" : list.title), isNew ? null : badge(list.status),
      h("div", { class: "end" }, isNew ? h("button", { class: "btn primary", onclick: save }, "Save") : h("button", { class: "btn plain red", onclick: remove }, "Delete list"))),
    h("div", { class: "layout" },
      h("div", { class: "main" },
        card(null, h("div", { class: "vstack" },
          field("Title", bind("title", { placeholder: "Old-school Lisbon" })),
          field("Intro", bind("lede", { placeholder: "One or two lines under the title." }, "textarea")),
          field("Closing line", bind("closing", { placeholder: "Hungry yet?" }, "textarea")))),
        h("section", { class: "card" }, h("div", { class: "hd" }, placesTitle, h("div", { class: "end" }, h("span", { class: "small muted" }, "Drag to reorder"))),
          h("div", { style: "height:8px" }), placesBox)),
      h("div", { class: "aside" },
        statusCard,
        card("Cover", coverBox),
        card("Schedule", h("div", { class: "vstack" },
          h("div", { class: "grid2" }, field("Show from", bind("starts_at", { type: "date" })), field("Show until", bind("ends_at", { type: "date" }))),
          h("p", { class: "help", style: "margin:0" }, "Both days included, Lisbon time. Leave empty to show it always."))),
        card("Organization", h("div", { class: "vstack" },
          h("div", { class: "field" }, h("span", {}, "Kind"), seg([["ranked", "Ranked"], ["tagged", "Tagged"]], () => f.kind, (v) => { f.kind = v; changed(); drawPlaces(); }),
            h("span", { class: "hint" }, "Ranked lists are numbered. In tagged lists each place gets a short tag.")),
          field("URL slug", slugIn, isNew ? "Can't be changed once the list is created." : null),
          h("div", { class: "grid2" }, field("City", bind("city")), field("Position", bind("position", { type: "number" }))),
          h("label", { class: "check" }, h("input", { type: "checkbox", checked: f.featured, onchange: (e) => { f.featured = e.target.checked; changed(); } }),
            h("span", {}, h("b", {}, "Featured"), h("small", {}, "Shown first in Explore."))),
          field("Badge", bind("badge", { placeholder: "Optional badge slug" }), "A list with a badge needs an end date."),
          field("Last checked", bind("checked", { type: "date" }))))))));
}

// ---------- Start ----------

async function start() {
  config = await fetch("/v1/admin/config").then((r) => r.json());
  await route();
}

start().catch((e) => root.replaceChildren(h("div", { class: "signin" }, h("div", { class: "card" }, h("h1", {}, "The admin page couldn't start"), h("p", { class: "muted" }, e.message)))));
