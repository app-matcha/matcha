// Matcha admin: edit places, photos, dishes and curated lists. No build step: plain modules served by the API.

const app = document.getElementById("app");
const WEEKDAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
const STATUSES = ["draft", "live", "paused", "closed"];
const MISSING = {
  hero_photo: "hero photo", name: "name", address: "address", location: "location", area: "area (location outside every area)",
  cuisine_tags: "a cuisine tag", price_level: "price level", opening_hours: "opening hours",
};

let config = null;
let tagsCache = null;

// ---------- DOM helpers ----------

function h(tag, attrs = {}, ...children) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k.startsWith("on")) el.addEventListener(k.slice(2), v);
    else if (k === "class") el.className = v;
    else if (k === "value") el.value = v;
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, v);
  }
  for (const c of children.flat()) {
    if (c == null || c === false) continue;
    el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
  return el;
}

function render(...nodes) {
  app.replaceChildren(...nodes.flat().filter((n) => n != null && n !== false && n !== 0));
}

function toast(text, error = false) {
  const t = document.getElementById("toast");
  t.textContent = text;
  t.className = "toast" + (error ? " error" : "");
  t.hidden = false;
  clearTimeout(toast.timer);
  toast.timer = setTimeout(() => (t.hidden = true), error ? 7000 : 2500);
}

const pill = (text, kind = text) => h("span", { class: `pill ${kind}` }, text);
const field = (label, input) => h("label", {}, label, input);
const opt = (value, label, selected) => h("option", { value, selected: selected ? true : null }, label);

// ---------- Session (Supabase email code) ----------

const SESSION_KEY = "matcha-admin-session";

function session() {
  try { return JSON.parse(localStorage.getItem(SESSION_KEY)); } catch { return null; }
}

function saveSession(s) {
  if (!s) return localStorage.removeItem(SESSION_KEY);
  localStorage.setItem(SESSION_KEY, JSON.stringify({
    access_token: s.access_token, refresh_token: s.refresh_token,
    expires_at: s.expires_at || Math.floor(Date.now() / 1000) + (s.expires_in || 3600), email: s.user?.email || s.email,
  }));
}

async function auth(path, body) {
  const res = await fetch(`${config.supabase_url}/auth/v1/${path}`, {
    method: "POST",
    headers: { apikey: config.supabase_anon_key, "Content-Type": "application/json" },
    body: JSON.stringify(body),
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
  } catch {
    saveSession(null);
    return null;
  }
}

// ---------- API ----------

async function api(method, path, body, { raw = false } = {}) {
  const token = await accessToken();
  if (!token) { location.hash = "#/login"; throw new Error("Signed out"); }
  const headers = { Authorization: `Bearer ${token}` };
  let payload = body;
  if (body !== undefined && !(body instanceof FormData)) {
    headers["Content-Type"] = "application/json";
    payload = JSON.stringify(body);
  }
  const res = await fetch(path, { method, headers, body: payload });
  if (res.status === 401) { saveSession(null); location.hash = "#/login"; throw new Error("Signed out"); }
  if (res.status === 204) return null;
  const data = await res.json().catch(() => null);
  if (!res.ok) {
    const err = new Error(data?.detail || data?.title || `Request failed (${res.status})`);
    err.status = res.status;
    err.data = data;
    throw err;
  }
  return raw ? res : data;
}

async function tags() {
  if (!tagsCache) tagsCache = await api("GET", "/v1/tags");
  return tagsCache;
}

async function uploadPhoto(file, restaurantId) {
  const form = new FormData();
  form.append("file", file);
  const q = restaurantId ? `?restaurant_id=${encodeURIComponent(restaurantId)}` : "";
  const { url } = await api("POST", `/v1/admin/photos${q}`, form);
  return url;
}

function guard(fn) {
  return async (...args) => {
    try { return await fn(...args); } catch (e) {
      if (e.message !== "Signed out") toast(e.message, true);
    }
  };
}

// ---------- Router ----------

const routes = [
  [/^#\/login$/, loginPage],
  [/^#\/places$/, placesPage],
  [/^#\/places\/new$/, newPlacePage],
  [/^#\/places\/([0-9a-f-]{36})$/, placePage],
  [/^#\/lists$/, listsPage],
  [/^#\/lists\/new$/, () => listPage(null)],
  [/^#\/lists\/([a-z0-9-]+)$/, listPage],
];

async function route() {
  const hash = location.hash || "#/places";
  const s = session();
  if (!s && hash !== "#/login") { location.hash = "#/login"; return; }
  document.getElementById("nav").hidden = !s;
  document.querySelectorAll("[data-nav]").forEach((a) => a.classList.toggle("on", hash.startsWith(`#/${a.dataset.nav}`)));
  const who = document.getElementById("who");
  who.replaceChildren(...(s ? [h("span", {}, s.email || ""), h("button", { class: "link", onclick: signOut }, "Sign out")] : []));
  for (const [re, page] of routes) {
    const m = hash.match(re);
    if (m) {
      render(h("p", { class: "muted" }, "Loading…"));
      try { await page(...m.slice(1)); } catch (e) {
        if (e.message === "Signed out") return;
        if (e.status === 403) render(notAdmin());
        else render(h("div", { class: "card" }, h("h2", {}, "Something went wrong"), h("p", {}, e.message)));
      }
      return;
    }
  }
  location.hash = "#/places";
}

function signOut() {
  saveSession(null);
  location.hash = "#/login";
}

function notAdmin() {
  return h("div", { class: "card" },
    h("h2", {}, "This account is not an admin"),
    h("p", {}, `${session()?.email || "This account"} is signed in, but it is not in MATCHA_ADMIN_EMAILS on the server.`),
    h("button", { onclick: signOut }, "Sign in with another email"));
}

// ---------- Login ----------

function loginPage() {
  if (!config.supabase_anon_key) {
    render(h("div", { class: "login" }, h("div", { class: "card" }, h("h2", {}, "Sign-in is not set up"),
      h("p", {}, "Set SUPABASE_ANON_KEY on the server (the project's publishable key) and restart the API."))));
    return;
  }
  const email = h("input", { type: "email", placeholder: "you@example.com", autocomplete: "email", required: true });
  const code = h("input", { inputmode: "numeric", autocomplete: "one-time-code", placeholder: "Code from the email" });
  const step2 = h("div", { hidden: true }, h("p", { class: "muted" }, "We sent a code. Enter it here."), code, h("p"),
    h("button", { class: "primary", type: "submit" }, "Sign in"));
  const sendBtn = h("button", { class: "primary", type: "submit" }, "Email me a code");
  let sent = false;
  const form = h("form", {
    onsubmit: guard(async (e) => {
      e.preventDefault();
      if (!sent) {
        sendBtn.disabled = true;
        try {
          await auth("otp", { email: email.value.trim(), create_user: false });
        } finally { sendBtn.disabled = false; }
        sent = true;
        sendBtn.hidden = true;
        email.disabled = true;
        step2.hidden = false;
        code.focus();
      } else {
        const s = await auth("verify", { type: "email", email: email.value.trim(), token: code.value.trim() });
        saveSession(s);
        location.hash = "#/places";
      }
    }),
  }, field("Email", email), h("p"), sendBtn, step2);
  render(h("div", { class: "login" }, h("div", { class: "card" }, h("h1", {}, "Sign in"),
    h("p", { class: "muted" }, "Use the email of an admin account. Only existing accounts can sign in."), form)));
  email.focus();
}

// ---------- Places ----------

async function placesPage() {
  const params = new URLSearchParams(sessionStorage.getItem("places-filter") || "");
  const q = h("input", { class: "search", type: "search", placeholder: "Search by name or slug", value: params.get("q") || "" });
  const status = h("select", {}, opt("", "Any status"), STATUSES.map((s) => opt(s, s, params.get("status") === s)));
  const body = h("tbody");
  const count = h("span", { class: "muted" });
  const more = h("button", { hidden: true }, "Load more");
  let offset = 0;

  const load = guard(async (append = false) => {
    if (!append) offset = 0;
    const p = new URLSearchParams();
    if (q.value.trim()) p.set("q", q.value.trim());
    if (status.value) p.set("status", status.value);
    sessionStorage.setItem("places-filter", p.toString());
    p.set("limit", "50");
    p.set("offset", String(offset));
    const page = await api("GET", `/v1/admin/restaurants?${p}`);
    const rows = page.items.map((r) => h("tr", { class: "click", onclick: () => (location.hash = `#/places/${r.id}`) },
      h("td", {}, r.hero_photo_url ? h("img", { class: "thumb", src: r.hero_photo_url, loading: "lazy", alt: "" }) : h("div", { class: "thumb" })),
      h("td", {}, h("strong", {}, r.name), h("div", { class: "muted small" }, r.slug)),
      h("td", {}, pill(r.status), " ", r.highlight ? pill(r.highlight) : null),
      h("td", {}, r.area || h("span", { class: "muted" }, "—")),
      h("td", { class: "small" }, r.missing.length ? h("span", { style: "color: var(--warn)" }, "Needs " + r.missing.map((m) => MISSING[m] || m).join(", ")) : h("span", { class: "muted" }, "Ready")),
    ));
    if (append) body.append(...rows); else body.replaceChildren(...rows);
    offset += page.items.length;
    count.textContent = `${page.total} place${page.total === 1 ? "" : "s"}`;
    more.hidden = offset >= page.total;
  });

  let timer;
  q.addEventListener("input", () => { clearTimeout(timer); timer = setTimeout(() => load(), 250); });
  status.addEventListener("change", () => load());
  more.addEventListener("click", () => load(true));

  render(
    h("div", { class: "row spread" }, h("h1", {}, "Places"), h("button", { class: "primary", onclick: () => (location.hash = "#/places/new") }, "New place")),
    h("div", { class: "card" }, h("div", { class: "row" }, q, status, count)),
    h("table", {}, h("thead", {}, h("tr", {}, h("th", { style: "width:64px" }, ""), h("th", {}, "Place"), h("th", {}, "Status"), h("th", {}, "Area"), h("th", {}, "To publish"))), body),
    h("p", {}, more),
  );
  await load();
}

function newPlacePage() {
  const name = h("input", { required: true });
  const lat = h("input", { placeholder: "38.7104" });
  const lng = h("input", { placeholder: "-9.1428" });
  const coords = h("input", { placeholder: "Paste “38.7104, -9.1428” from Google Maps" });
  coords.addEventListener("input", () => {
    const m = coords.value.match(/(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)/);
    if (m) { lat.value = m[1]; lng.value = m[2]; }
  });
  const form = h("form", {
    onsubmit: guard(async (e) => {
      e.preventDefault();
      const location_ = lat.value && lng.value ? { lat: Number(lat.value), lng: Number(lng.value) } : null;
      const place = await api("POST", "/v1/admin/restaurants", { name: name.value, location: location_ });
      toast("Draft created");
      location.hash = `#/places/${place.id}`;
    }),
  }, h("div", { class: "grid" }, field("Name", name), field("Coordinates", coords), field("Latitude", lat), field("Longitude", lng)),
  h("p", { class: "muted small" }, "The place starts as a draft. Add photos, tags, price and hours, then publish it."),
  h("button", { class: "primary", type: "submit" }, "Create draft"));
  render(h("p", {}, h("a", { href: "#/places" }, "← Places")), h("h1", {}, "New place"), h("div", { class: "card" }, form));
  name.focus();
}

const minutes = (text) => {
  const m = text.trim().match(/^(\d{1,2})(?::|h)?(\d{2})?$/);
  if (!m) return null;
  return Number(m[1]) * 60 + Number(m[2] || 0);
};
const hhmm = (min) => `${String(Math.floor(min / 60) % 24).padStart(2, "0")}:${String(min % 60).padStart(2, "0")}`;

function hoursText(hours, weekday) {
  return hours.filter((x) => x.weekday === weekday).sort((a, b) => a.opens_minute - b.opens_minute)
    .map((x) => `${hhmm(x.opens_minute)}-${x.closes_minute === 1440 ? "24:00" : hhmm(x.closes_minute)}`).join(", ");
}

function parseHours(text, weekday) {
  const out = [];
  for (const part of text.split(",").map((s) => s.trim()).filter(Boolean)) {
    if (/^closed$/i.test(part)) continue;
    const [a, b] = part.split(/\s*[-–]\s*/);
    const opens = a != null ? minutes(a) : null;
    let closes = b != null ? minutes(b) : null;
    if (opens == null || closes == null) throw new Error(`${WEEKDAYS[weekday - 1]}: “${part}” should look like 12:00-15:00`);
    if (closes === 0) closes = 1440;
    out.push({ weekday, opens_minute: opens, closes_minute: closes });
  }
  return out;
}

function photoStrip(state, key, { restaurantId, hero = false, onChange }) {
  const wrap = h("div", { class: "photos" });
  const draw = () => {
    const urls = state[key];
    const tiles = urls.map((url, i) => h("div", { class: "photo" },
      h("a", { href: url, target: "_blank", rel: "noopener" }, h("img", { src: url, loading: "lazy", alt: "" })),
      hero ? h("span", { class: "num" }, String(i + 2)) : null,
      h("div", { class: "tools" },
        h("button", { type: "button", disabled: i === 0, title: "Move left", onclick: () => { [urls[i - 1], urls[i]] = [urls[i], urls[i - 1]]; draw(); onChange?.(); } }, "←"),
        h("button", { type: "button", disabled: i === urls.length - 1, title: "Move right", onclick: () => { [urls[i + 1], urls[i]] = [urls[i], urls[i + 1]]; draw(); onChange?.(); } }, "→"),
        hero ? h("button", { type: "button", onclick: () => {
          const old = state.hero_photo_url;
          state.hero_photo_url = url;
          urls.splice(i, 1);
          if (old) urls.unshift(old);
          onChange?.();
        } }, "Make hero") : null,
        h("button", { type: "button", class: "danger", onclick: () => { urls.splice(i, 1); draw(); onChange?.(); } }, "Remove"),
      )));
    wrap.replaceChildren(...tiles, dropZone(async (files) => {
      for (const f of files) state[key].push(await uploadPhoto(f, restaurantId));
      draw();
      onChange?.();
    }, () => {
      const url = prompt("Photo URL (https)");
      if (url) { state[key].push(url.trim()); draw(); onChange?.(); }
    }));
  };
  draw();
  return wrap;
}

function dropZone(onFiles, onUrl) {
  const input = h("input", { type: "file", accept: "image/jpeg,image/png,image/webp,image/heic", multiple: true, hidden: true });
  const zone = h("div", { class: "drop" }, "Drop photos or click to upload", input);
  const run = guard(async (files) => {
    if (!files.length) return;
    zone.firstChild.textContent = "Uploading…";
    try { await onFiles([...files]); } finally { zone.firstChild.textContent = "Drop photos or click to upload"; }
  });
  zone.addEventListener("click", (e) => { if (e.target !== input) input.click(); });
  input.addEventListener("change", () => run(input.files));
  zone.addEventListener("dragover", (e) => { e.preventDefault(); zone.classList.add("over"); });
  zone.addEventListener("dragleave", () => zone.classList.remove("over"));
  zone.addEventListener("drop", (e) => { e.preventDefault(); zone.classList.remove("over"); run(e.dataTransfer.files); });
  return h("div", {}, zone, onUrl ? h("button", { type: "button", class: "link small", onclick: onUrl }, "or add by URL") : null);
}

async function placePage(id) {
  const [place, allTags] = await Promise.all([api("GET", `/v1/admin/restaurants/${id}`), tags()]);
  drawPlace(place, allTags);
}

function drawPlace(place, allTags) {
  const state = {
    hero_photo_url: place.hero_photo_url,
    photos: [...place.photos],
    menu_photos: [...place.menu_photos],
    dishes: place.dishes.map((d) => ({ ...d })),
    tags: new Set(place.tags),
  };
  const id = place.id;
  const inp = (key, attrs = {}) => h("input", { value: place[key] ?? "", ...attrs });
  const name = inp("name");
  const address = inp("address");
  const phone = inp("phone");
  const website = inp("website", { placeholder: "https://" });
  const lat = h("input", { value: place.location?.lat ?? "" });
  const lng = h("input", { value: place.location?.lng ?? "" });
  const priceLevel = h("select", {}, opt("", "—"), [1, 2, 3, 4].map((n) => opt(n, "€".repeat(n), place.price_level === n)));
  const priceRange = inp("price_range", { placeholder: "€15–20 or €50+" });
  const menuUrl = inp("menu_url", { placeholder: "https://" });
  const bookingUrl = inp("booking_url", { placeholder: "TheFork, Instagram, site… or tel:" });
  const highlight = h("select", {}, opt("", "No mark"), opt("hot", "Hot", place.highlight === "hot"), opt("new", "New", place.highlight === "new"));
  const hoursInputs = WEEKDAYS.map((_, i) => h("input", { value: hoursText(place.hours, i + 1), placeholder: "Closed" }));

  // Hero + gallery
  const heroBox = h("div");
  const gallery = h("div");
  const drawPhotos = () => {
    heroBox.replaceChildren(state.hero_photo_url
      ? h("div", { class: "photo hero" }, h("a", { href: state.hero_photo_url, target: "_blank", rel: "noopener" }, h("img", { src: state.hero_photo_url, alt: "" })), h("span", { class: "num" }, "1"))
      : h("div", { class: "drop", onclick: () => {} }, "No hero photo yet. Upload to the gallery and pick “Make hero”."));
    gallery.replaceChildren(photoStrip(state, "photos", { restaurantId: id, hero: true, onChange: drawPhotos }));
  };
  drawPhotos();

  // Dishes
  const dishesBox = h("div");
  const drawDishes = () => {
    dishesBox.replaceChildren(
      h("table", {}, h("thead", {}, h("tr", {}, h("th", {}, "Photo"), h("th", {}, "Dish"), h("th", {}, "Price (€)"), h("th", {}, ""))),
        h("tbody", {}, state.dishes.map((d, i) => {
          const nameIn = h("input", { value: d.name, oninput: (e) => (d.name = e.target.value) });
          const priceIn = h("input", { value: d.price_cents != null ? (d.price_cents / 100).toFixed(2) : "", style: "width: 90px",
            oninput: (e) => { const v = e.target.value.replace(",", ".").trim(); d.price_cents = v === "" ? null : Math.round(Number(v) * 100); } });
          const file = h("input", { type: "file", accept: "image/*", hidden: true, onchange: guard(async (e) => {
            if (!e.target.files[0]) return;
            d.photo_url = await uploadPhoto(e.target.files[0], id);
            drawDishes();
          }) });
          return h("tr", {},
            h("td", {}, h("div", { style: "cursor:pointer", title: "Upload a photo", onclick: () => file.click() },
              d.photo_url ? h("img", { class: "thumb", src: d.photo_url, alt: "" }) : h("div", { class: "thumb drop", style: "width:48px;height:48px;font-size:10px" }, "+")), file),
            h("td", {}, nameIn),
            h("td", {}, priceIn),
            h("td", {}, h("div", { class: "row" },
              h("button", { type: "button", class: "link", disabled: i === 0, onclick: () => { [state.dishes[i - 1], state.dishes[i]] = [state.dishes[i], state.dishes[i - 1]]; drawDishes(); } }, "↑"),
              h("button", { type: "button", class: "link", disabled: i === state.dishes.length - 1, onclick: () => { [state.dishes[i + 1], state.dishes[i]] = [state.dishes[i], state.dishes[i + 1]]; drawDishes(); } }, "↓"),
              d.photo_url ? h("button", { type: "button", class: "link", onclick: () => { d.photo_url = null; drawDishes(); } }, "No photo") : null,
              h("button", { type: "button", class: "link danger", onclick: () => { state.dishes.splice(i, 1); drawDishes(); } }, "Remove"))));
        }))),
      h("p", {}, h("button", { type: "button", onclick: () => { state.dishes.push({ name: "", price_cents: null, photo_url: null }); drawDishes(); } }, "Add dish")));
  };
  drawDishes();

  // Tags
  const byKind = {};
  allTags.forEach((t) => (byKind[t.kind] ??= []).push(t));
  const tagsBox = h("div", {}, Object.entries(byKind).map(([kind, list]) => h("div", {},
    h("div", { class: "kind" }, kind),
    h("div", { class: "tags" }, list.map((t) => {
      const el = h("span", { class: "tag" + (state.tags.has(t.slug) ? " on" : "") }, t.label);
      el.addEventListener("click", () => {
        state.tags.has(t.slug) ? state.tags.delete(t.slug) : state.tags.add(t.slug);
        el.classList.toggle("on");
      });
      return el;
    })))));

  const collect = () => {
    const hours = hoursInputs.flatMap((input, i) => parseHours(input.value, i + 1));
    const hasLoc = lat.value.trim() !== "" && lng.value.trim() !== "";
    return {
      name: name.value, address: address.value, phone: phone.value, website: website.value,
      location: hasLoc ? { lat: Number(lat.value), lng: Number(lng.value) } : null,
      price_level: priceLevel.value ? Number(priceLevel.value) : null,
      price_range: priceRange.value, menu_url: menuUrl.value, booking_url: bookingUrl.value,
      hero_photo_url: state.hero_photo_url, photos: state.photos, menu_photos: state.menu_photos,
      dishes: state.dishes.filter((d) => d.name.trim()), tags: [...state.tags], hours,
      highlight: highlight.value || null,
    };
  };

  const save = guard(async () => {
    const updated = await api("PUT", `/v1/admin/restaurants/${id}`, collect());
    toast("Saved");
    drawPlace(updated, allTags);
  });

  const action = (label, path, cls, confirmText) => h("button", { type: "button", class: cls, onclick: guard(async () => {
    if (confirmText && !confirm(confirmText)) return;
    await api("PUT", `/v1/admin/restaurants/${id}`, collect());
    let body;
    if (path === "close") body = { reason: prompt("Why is it closing? (optional)", "closed_by_curator") || null };
    try {
      const updated = await api("POST", `/v1/admin/restaurants/${id}/${path}`, body);
      toast(`${label} done`);
      drawPlace(updated, allTags);
    } catch (e) {
      if (e.data?.missing) throw new Error("Can't publish yet. Missing: " + e.data.missing.map((m) => MISSING[m] || m).join(", "));
      throw e;
    }
  }) }, label);

  const actions = [];
  if (place.status === "draft" || place.status === "paused") actions.push(action("Save and publish", "publish", "go"));
  if (place.status === "live") actions.push(action("Pause", "pause", "", "Hide this place from the app until it is published again?"));
  if (place.status !== "closed") actions.push(action("Close for good", "close", "danger", "Mark this place as permanently closed? This can't be undone here."));

  render(
    h("p", {}, h("a", { href: "#/places" }, "← Places")),
    h("div", { class: "row spread" },
      h("div", {}, h("h1", { style: "margin-bottom:4px" }, place.name),
        h("div", { class: "row" }, pill(place.status), place.highlight ? pill(place.highlight) : null,
          h("span", { class: "muted small" }, `${place.slug} · ${place.area_name || "no area"}${place.source ? ` · from ${place.source}` : ""}`),
          place.status_reason ? h("span", { class: "muted small" }, `(${place.status_reason})`) : null))),
    place.missing.length && place.status !== "closed"
      ? h("div", { class: "card", style: "border-color:#f0c27a;background:var(--warn-tint)" }, h("strong", {}, "To publish it still needs: "), place.missing.map((m) => MISSING[m] || m).join(", "))
      : null,
    h("div", { class: "card" }, h("h2", {}, "Basics"),
      h("div", { class: "grid" }, field("Name", name), field("Address", address), field("Phone", phone), field("Website", website),
        field("Latitude", lat), field("Longitude", lng), field("Price level", priceLevel), field("Price per person", priceRange),
        field("Menu link", menuUrl), field("Booking link", bookingUrl), field("Hot or new (deck priority)", highlight))),
    h("div", { class: "card" }, h("h2", {}, "Photos"),
      h("p", { class: "muted small" }, "Photo 1 is the hero. Lists refer to photos by these numbers."),
      h("div", { class: "row", style: "align-items:flex-start" }, heroBox, gallery)),
    h("div", { class: "card" }, h("h2", {}, "Dishes"), dishesBox),
    h("div", { class: "card" }, h("h2", {}, "Menu photos"), photoStrip(state, "menu_photos", { restaurantId: id })),
    h("div", { class: "card" }, h("h2", {}, "Tags"), tagsBox),
    h("div", { class: "card" }, h("h2", {}, "Opening hours"),
      h("p", { class: "muted small" }, "One or more ranges per day, such as “12:00-15:00, 19:00-23:30”. Past midnight is fine: “19:00-02:00”. Leave empty when closed."),
      h("table", { class: "hours" }, h("tbody", {}, WEEKDAYS.map((d, i) => h("tr", {}, h("td", { style: "width:60px" }, d), h("td", {}, hoursInputs[i])))))),
    h("div", { class: "sticky-actions" }, h("button", { class: "primary", onclick: save }, "Save"), ...actions,
      h("span", { class: "muted small" }, place.status === "live" ? "Changes show in the app as soon as you save." : "Drafts are hidden from the app.")),
  );
}

// ---------- Lists ----------

async function listsPage() {
  const lists = await api("GET", "/v1/admin/lists");
  render(
    h("div", { class: "row spread" }, h("h1", {}, "Lists"), h("button", { class: "primary", onclick: () => (location.hash = "#/lists/new") }, "New list")),
    h("table", {}, h("thead", {}, h("tr", {}, h("th", {}, "List"), h("th", {}, "Status"), h("th", {}, "Places"), h("th", {}, "Dates"), h("th", {}, "To go live"))),
      h("tbody", {}, lists.map((l) => h("tr", { class: "click", onclick: () => (location.hash = `#/lists/${l.slug}`) },
        h("td", {}, h("strong", {}, l.title), l.featured ? " ★" : "", h("div", { class: "muted small" }, `${l.slug} · ${l.city} · ${l.kind}`)),
        h("td", {}, pill(l.status)),
        h("td", {}, l.place_count),
        h("td", { class: "small" }, l.starts_at || l.ends_at ? `${l.starts_at || "…"} → ${l.ends_at || "…"}` : h("span", { class: "muted" }, "Always")),
        h("td", { class: "small" }, l.issues.length ? h("span", { style: "color:var(--warn)" }, `${l.issues.length} issue${l.issues.length > 1 ? "s" : ""}`) : h("span", { class: "muted" }, "Ready")),
      )))),
    lists.length ? null : h("p", { class: "muted" }, "No lists yet."),
  );
}

async function listPage(slug) {
  const list = slug ? await api("GET", `/v1/admin/lists/${slug}`) : {
    slug: "", city: "lisbon", kind: "ranked", status: "draft", title: "", lede: "", closing: "", cover: null,
    starts_at: null, ends_at: null, badge: null, featured: false, position: 0, issues: [], places: [], checked: null,
  };
  drawList(list, !slug);
}

function drawList(list, isNew) {
  const places = list.places.map((p) => ({ ...p, photos: [...p.photos] }));
  let cover = list.cover;
  const inp = (key, attrs = {}) => h("input", { value: list[key] ?? "", ...attrs });
  const slugIn = inp("slug", { placeholder: "old-school-lisbon", disabled: !isNew });
  const city = inp("city");
  const kind = h("select", {}, opt("ranked", "Ranked (numbered)", list.kind === "ranked"), opt("tagged", "Tagged (each place has a tag)", list.kind === "tagged"));
  const status = h("select", {}, ["draft", "live", "archived"].map((s) => opt(s, s, list.status === s)));
  const title = inp("title");
  const lede = h("textarea", {}, list.lede || "");
  const closing = h("textarea", {}, list.closing || "");
  const startsAt = inp("starts_at", { type: "date" });
  const endsAt = inp("ends_at", { type: "date" });
  const badge = inp("badge", { placeholder: "Optional badge slug, needs an end date" });
  const featured = h("input", { type: "checkbox", checked: list.featured ? true : null });
  const position = inp("position", { type: "number" });
  const checked = inp("checked", { type: "date" });

  const itemsBox = h("div");
  const drawItems = () => {
    itemsBox.replaceChildren(...places.map((p, i) => {
      const layout = h("select", { onchange: (e) => { p.layout = e.target.value; drawItems(); } },
        opt("lead", "Lead (1 big photo)", p.layout === "lead"), opt("inset", "Inset (1 small photo)", p.layout === "inset"), opt("pair", "Pair (2 photos)", p.layout === "pair"));
      const need = p.layout === "pair" ? 2 : 1;
      const picker = h("div", { class: "pick" }, p.photo_urls.length
        ? p.photo_urls.map((url, n) => {
          const number = n + 1;
          const at = p.photos.indexOf(number);
          const isCover = cover === `${p.restaurant}/${number}`;
          return h("div", {
            class: "opt" + (at >= 0 ? " on" : "") + (isCover ? " cover" : ""),
            title: "Click to use this photo. Alt-click (Option-click) to make it the list cover.",
            onclick: (e) => {
              if (e.altKey) { cover = isCover ? null : `${p.restaurant}/${number}`; drawItems(); return; }
              if (at >= 0) p.photos.splice(at, 1); else p.photos.push(number);
              drawItems();
            },
          }, h("img", { src: url, loading: "lazy", alt: "" }), h("span", { class: "num" }, String(number)), at >= 0 ? h("span", { class: "order" }, String(at + 1)) : null);
        })
        : h("span", { class: "muted small" }, p.restaurant_id ? "This place has no photos yet. Add them on its page." : "Not in the catalog, so there are no photos to pick."));
      return h("div", { class: "item" },
        h("div", { class: "row spread" },
          h("div", { class: "row" }, h("h3", {}, `${i + 1}. ${p.name}`),
            p.restaurant_status ? pill(p.restaurant_status) : pill("not in catalog", "closed"),
            p.restaurant_id ? h("a", { href: `#/places/${p.restaurant_id}`, class: "small" }, "Open place") : null),
          h("div", { class: "row" },
            h("button", { type: "button", class: "link", disabled: i === 0, onclick: () => { [places[i - 1], places[i]] = [places[i], places[i - 1]]; drawItems(); } }, "↑"),
            h("button", { type: "button", class: "link", disabled: i === places.length - 1, onclick: () => { [places[i + 1], places[i]] = [places[i], places[i + 1]]; drawItems(); } }, "↓"),
            h("button", { type: "button", class: "link danger", onclick: () => { places.splice(i, 1); drawItems(); } }, "Remove"))),
        h("div", { class: "grid", style: "margin-top:8px" },
          field("Name shown", h("input", { value: p.name, oninput: (e) => (p.name = e.target.value) })),
          field("Tag", h("input", { value: p.tag || "", placeholder: "Date night", oninput: (e) => (p.tag = e.target.value) })),
          field("Layout", layout),
          field("What to order", h("input", { value: p.order || "", oninput: (e) => (p.order = e.target.value) }))),
        h("p"),
        field("Text", h("textarea", { oninput: (e) => (p.blurb = e.target.value) }, p.blurb || "")),
        h("div", { class: "kind" }, `Photos: pick ${need} in order (${p.photos.length} picked)`),
        picker);
    }), addPlace());
  };

  const addPlace = () => {
    const q = h("input", { class: "search", type: "search", placeholder: "Add a place: search by name" });
    const results = h("div", { class: "results", hidden: true });
    let timer;
    q.addEventListener("input", () => {
      clearTimeout(timer);
      timer = setTimeout(guard(async () => {
        if (!q.value.trim()) { results.hidden = true; return; }
        const page = await api("GET", `/v1/admin/restaurants?limit=10&q=${encodeURIComponent(q.value.trim())}`);
        results.hidden = false;
        results.replaceChildren(...page.items.map((r) => h("div", { onclick: guard(async () => {
          const full = await api("GET", `/v1/admin/restaurants/${r.id}`);
          places.push({
            restaurant: r.slug, place_id: r.source === "google" ? r.external_id : null, name: r.name, tag: null, layout: "lead",
            blurb: "", order: null, photos: [1], restaurant_id: r.id, restaurant_status: r.status,
            photo_urls: [full.hero_photo_url, ...full.photos].filter(Boolean),
          });
          drawItems();
        }) }, r.hero_photo_url ? h("img", { class: "thumb", style: "width:32px;height:32px", src: r.hero_photo_url, alt: "" }) : null,
        h("span", {}, r.name), pill(r.status))), page.items.length ? null : h("span", { class: "muted", style: "padding:6px 10px" }, "No places found"));
      }), 250);
    });
    return h("div", { class: "card" }, q, results);
  };
  drawItems();

  const save = guard(async () => {
    const theSlug = (isNew ? slugIn.value : list.slug).trim();
    if (!theSlug) throw new Error("The list needs a slug, such as old-school-lisbon");
    const body = {
      slug: theSlug, city: city.value, kind: kind.value, status: status.value, checked: checked.value || null,
      title: title.value, lede: lede.value, closing: closing.value, cover,
      starts_at: startsAt.value || null, ends_at: endsAt.value || null, badge: badge.value || null,
      featured: featured.checked, position: Number(position.value || 0),
      places: places.map((p) => ({ restaurant: p.restaurant, place_id: p.place_id, name: p.name, tag: p.tag, layout: p.layout, blurb: p.blurb, order: p.order, photos: p.photos })),
    };
    const saved = await api("PUT", `/v1/admin/lists/${encodeURIComponent(theSlug)}`, body);
    if (status.value === "live" && saved.status !== "live") toast(`Saved as ${saved.status}: fix the issues below to go live`, true);
    else toast(`Saved (${saved.status})`);
    if (isNew) history.replaceState(null, "", `#/lists/${theSlug}`);
    drawList(saved.list, false);
  });

  const remove = guard(async () => {
    if (!confirm(`Delete “${list.title}” for good? To hide it instead, set it to archived.`)) return;
    await api("DELETE", `/v1/admin/lists/${list.slug}`);
    toast("Deleted");
    location.hash = "#/lists";
  });

  render(
    h("p", {}, h("a", { href: "#/lists" }, "← Lists")),
    h("div", { class: "row" }, h("h1", { style: "margin:0" }, isNew ? "New list" : list.title), isNew ? null : pill(list.status)),
    h("p"),
    list.issues.length ? h("div", { class: "card", style: "border-color:#f0c27a;background:var(--warn-tint)" },
      h("strong", {}, "What stops it from going live"), h("ul", { class: "issues" }, list.issues.map((t) => h("li", {}, t)))) : null,
    h("div", { class: "card" }, h("h2", {}, "List"),
      h("div", { class: "grid" }, field("Slug", slugIn), field("City", city), field("Kind", kind), field("Status", status),
        field("Shown from", startsAt), field("Shown until (last day)", endsAt), field("Badge", badge), field("Position", position),
        field("Checked on", checked), h("label", { style: "flex-direction:row;align-items:center;gap:8px" }, featured, "Featured first in Explore")),
      h("p"),
      field("Title", title), h("p"), field("Lede", lede), h("p"), field("Closing line", closing),
      h("p", { class: "muted small" }, `Cover: ${cover || "none"}. Option-click a place's photo below to make it the cover.`)),
    h("h2", {}, "Places"),
    itemsBox,
    h("div", { class: "sticky-actions" }, h("button", { class: "primary", onclick: save }, "Save"),
      isNew ? null : h("button", { class: "danger", onclick: remove }, "Delete"),
      h("span", { class: "muted small" }, "A list goes live only when its status is live and nothing below stops it.")),
  );
}

// ---------- Start ----------

async function start() {
  config = await fetch("/v1/admin/config").then((r) => r.json());
  window.addEventListener("hashchange", route);
  await route();
}

start().catch((e) => render(h("div", { class: "card" }, h("h2", {}, "The admin page could not start"), h("p", {}, e.message))));
