// Pure helpers shared by the chat and the tests (no DOM here).
(function (root, factory) {
  const api = factory();
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.CCCore = api;
})(typeof self !== "undefined" ? self : this, function () {
  const POSITIONS = ["top-left", "middle-left", "bottom-left"];
  const THEMES = ["default", "midnight", "light"];

  function position(p) {
    return POSITIONS.includes(p) ? p : POSITIONS[0];
  }

  function theme(t) {
    return THEMES.includes(t) ? t : "default";
  }

  /** "#3ddc84" -> "61, 220, 132"; [61,220,132] works too; anything else -> null. */
  function rgb(c) {
    if (Array.isArray(c) && c.length >= 3 && c.slice(0, 3).every((v) => Number.isFinite(Number(v)))) {
      return c.slice(0, 3).map((v) => Math.max(0, Math.min(255, Math.round(Number(v))))).join(", ");
    }
    if (typeof c !== "string") return null;
    const m = c.trim().match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
    if (!m) return null;
    let h = m[1];
    if (h.length === 3) h = h.split("").map((x) => x + x).join("");
    const n = parseInt(h, 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255].join(", ");
  }

  // chat

  /** Length in characters (code points), the same way the Lua side counts. */
  function charLen(s) {
    let n = 0;
    for (const _ of String(s ?? "")) n++;
    return n;
  }

  /** First max characters, never splitting a surrogate pair. */
  function cutChars(s, max) {
    s = String(s ?? "");
    if (s.length <= max) return s;
    let out = "", n = 0;
    for (const ch of s) {
      if (n++ >= max) break;
      out += ch;
    }
    return out;
  }

  function luminance(c) {
    const f = (v) => ((v /= 255) <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4));
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2]);
  }

  /** Text on a fill of this colour ("r, g, b"): white, or near-black when the fill is light. Same rule as concept_ui. */
  function onColour(colour) {
    const c = String(colour || "").split(",").map(Number);
    if (c.length < 3 || c.some((v) => !Number.isFinite(v))) return "255, 255, 255";
    return luminance(c) > 0.179 ? "17, 19, 27" : "255, 255, 255";
  }

  /** At most 3 accent marks on one letter: "zalgo" text piles hundreds up and covers the rows around it.
   *  Three still fits Vietnamese and Thai, which stack two or three. */
  function tameMarks(s) {
    return String(s ?? "").replace(/(\p{M}{3})\p{M}+/gu, "$1");
  }

  function escapeHtml(s) {
    return String(s ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  /**
   * FiveM chat codes: ^0-^9 colour, ^* bold, ^_ underline, ^~ strikethrough, ^= both, ^r reset.
   * Returns [{ text, color: "0".."9" | null, bold, under, strike }].
   */
  function colorSegments(text) {
    const out = [];
    let color = null;
    let bold = false;
    let under = false;
    let strike = false;
    let buf = "";
    const push = () => buf && out.push({ text: buf, color, bold, under, strike });
    const s = String(text ?? "");
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      const next = s[i + 1];
      if (ch === "^" && next !== undefined && /[0-9*_~=r]/.test(next)) {
        push();
        buf = "";
        if (/[0-9]/.test(next)) color = next;
        else if (next === "*") bold = true;
        else if (next === "_") under = true;
        else if (next === "~") strike = true;
        else if (next === "=") under = strike = true;
        else color = null, bold = under = strike = false;
        i++;
        continue;
      }
      buf += ch;
    }
    push();
    return out;
  }

  /** The text without its ^ codes, for comparing words. */
  function stripCodes(text) {
    return colorSegments(text).map((seg) => seg.text).join("");
  }

  /** Colour codes to safe HTML (text escaped). */
  function colorHtml(text) {
    return colorSegments(text)
      .map((seg) => {
        const t = escapeHtml(seg.text);
        if (seg.color === null && !seg.bold && !seg.under && !seg.strike) return t;
        const cls = [seg.color !== null ? "c" + seg.color : "", seg.bold ? "b" : "", seg.under ? "u" : "", seg.strike ? "s" : ""]
          .filter(Boolean).join(" ");
        return `<span class="${cls}">${t}</span>`;
      })
      .join("");
  }

  /**
   * Default-chat style template: {0}, {1}… become the escaped, colourised args and {name} the params.
   * The template itself is trusted (it comes from a server script).
   */
  function formatTemplate(tpl, args, params) {
    return String(tpl).replace(/\{(\d+|[A-Za-z_][\w]*)\}/g, (all, key) => {
      if (/^\d+$/.test(key)) return colorHtml(args[Number(key)] ?? "");
      return params && Object.prototype.hasOwnProperty.call(params, key) ? colorHtml(params[key]) : all;
    });
  }

  /**
   * The template a message uses: "@id" names a registered one, and "@default" inside a template is
   * replaced by the default one (that is how the default chat's hooks wrap a message). null = plain row.
   */
  function resolveTemplate(msg, templates) {
    let tpl = msg.template || (msg.templateId && msg.templateId !== "default" ? templates[msg.templateId] : null);
    if (!tpl) return null;
    // only a whole "@id" names a registered template; "@default <small>{time}</small>" keeps its extra markup
    const ref = /^@([\w-]+)$/.exec(tpl);
    if (ref) tpl = templates[ref[1]] || templates.default;
    return tpl.replace(/@default/g, templates.default);
  }

  const WEATHER = ["EXTRASUNNY", "CLEAR", "CLOUDS", "OVERCAST", "RAIN", "CLEARING", "THUNDER", "SMOG", "FOGGY", "XMAS", "SNOW", "SNOWLIGHT", "BLIZZARD", "HALLOWEEN", "NEUTRAL"];

  /** What kind of value an argument wants, from its name, its help or the "(type: x)" ox_lib adds to the help:
   *  "player" | "item" | "vehicle" | "weather" | null. */
  function paramKind(p) {
    if (!p || typeof p !== "object") return null;
    const name = String(p.name || "").toLowerCase().replace(/[\s_-]/g, "");
    const help = String(p.help || "").toLowerCase();
    const type = String(p.type || (help.match(/\(type:\s*(\w+)\)/) || [])[1] || "").toLowerCase();
    if (type === "playerid" || /^(target|player|playerid|targetid|serverid|pid)$/.test(name)) return "player";
    if (/^(id|who)$/.test(name) && /player|server id/.test(help)) return "player";
    if (/^(item|itemname)$/.test(name)) return "item";
    if (/^(model|vehicle|veh|car|vehiclemodel|spawncode|spawnname)$/.test(name) && !/\b(ped|prop|object|weapon)\b/.test(help)) return "vehicle";
    if (/^weather(type)?$/.test(name)) return "weather";
    return null;
  }

  /** Values written into the help: "on | off | next", "poly, box, sphere", "spawn (default) | clear".
   *  Only one-word choices count; a comma list must be choices only, so a sentence never turns into values. */
  function helpOptions(help) {
    let h = String(help || "").replace(/\(type:[^)]*\)/gi, "").trim();
    let pieces;
    if (h.includes("|")) pieces = h.split("|");
    else if (h.includes(",") && h.length <= 80) pieces = h.split(",");
    else return [];
    const words = pieces.map((x) => x.replace(/\([^)]*\)/g, "").replace(/^optional\b/i, "").trim());
    const ok = words.filter((w) => /^[\p{L}\p{N}_.:-]+$/u.test(w));
    if (ok.length < 2) return [];
    if (!h.includes("|") && ok.length !== words.length) return [];
    return ok;
  }

  function toOptions(raw, limit) {
    const out = [];
    const seen = new Set();
    for (const o of raw) {
      const value = String(o && typeof o === "object" ? o.value ?? "" : o ?? "").trim();
      if (!value || /\s/.test(value) || seen.has(value)) continue;
      seen.add(value);
      const label = o && typeof o === "object" && o.label != null ? String(o.label) : "";
      out.push({ value, label });
      if (out.length >= limit) break;
    }
    return out;
  }

  /** The values one argument takes, best source first:
   *  1. param.options (strings or { value, label }) or a name like "dealer|workshop|fence"
   *  2. what the argument is (paramKind) and the lists the client sent: players, items, vehicles; weather is built in
   *  3. choices written in its help.
   *  Values with spaces are left out: the command would get them as two arguments. */
  // the values of one argument, worked out once per argument and per list (not on every key typed)
  const optionCache = new WeakMap();

  function paramOptions(p, lists) {
    if (!p || typeof p !== "object") return [];
    const L = lists || {};
    const kind = paramKind(p);
    const src = kind === "weather" ? L.weather : kind ? L[kind + "s"] : null;
    const hit = optionCache.get(p);
    if (hit && hit.src === src) return hit.out;
    const out = buildOptions(p, L, kind);
    optionCache.set(p, { src, out });
    return out;
  }

  function buildOptions(p, L, kind) {
    if (Array.isArray(p.options)) return toOptions(p.options, 5000); // the typed prefix filters them, the list shows maxOptions
    if (typeof p.name === "string" && p.name.includes("|")) return toOptions(p.name.split("|"), 50);
    if (kind === "weather") return L.weather === false ? [] : toOptions(WEATHER, 50);
    if (kind && Array.isArray(L[kind + "s"])) return toOptions(L[kind + "s"], 5000);
    return toOptions(helpOptions(p.help), 50);
  }

  /** Command suggestions for what is typed. Returns { list, param, options, word }: param is the argument being typed,
   *  options its values matching what is typed so far (word): the value starts with it, or the label contains it. */
  function matchSuggestions(input, suggestions, max = 6, lists = null, maxOptions = 12) {
    const text = String(input || "");
    const none = { list: [], param: -1, options: [], word: "" };
    if (!text.startsWith("/")) return none;
    const parts = text.split(/ +/); // "/give  3 " is still the second argument
    const word = parts[0].toLowerCase();
    const typedArgs = parts.length - 1;
    if (typedArgs > 0) {
      const exact = suggestions.find((s) => s.name.toLowerCase() === word);
      if (!exact) return none;
      const param = typedArgs - 1;
      const cur = parts[parts.length - 1];
      const low = cur.toLowerCase();
      const all = paramOptions(exact.params[param], lists).filter((o) => o.value !== cur);
      const starts = all.filter((o) => o.value.toLowerCase().startsWith(low));
      const inLabel = low ? all.filter((o) => !o.value.toLowerCase().startsWith(low) && o.label.toLowerCase().includes(low)) : [];
      return { list: [exact], param, options: starts.concat(inLabel).slice(0, maxOptions), word: cur };
    }
    const list = suggestions.filter((s) => s.name.toLowerCase().startsWith(word));
    list.sort((a, b) => a.name.length - b.name.length || a.name.localeCompare(b.name));
    return { list: list.slice(0, max), param: -1, options: [], word: "" };
  }

  // /editchat's settings, the same rules as shared/settings.lua: unknown keys and values go, numbers stay in range
  const SETTING_RANGES = { scale: [0.6, 1.6], fade: [2, 60], rows: [4, 20], width: [360, 800], opacity: [0, 100] };
  const INPUT_NAMES = ["classic", "slim", "pill"];
  const STYLE_NAMES = ["classic", "glass", "depth", "neon", "minimal"];
  const MODE_NAMES = ["fade", "always", "hidden"];
  const TAB_NAMES = ["all", "ic", "ooc"];
  const COLOR_KEYS = ["accent", "nameColor", "cmdColor", "textColor"];
  /** "#abc" or "#AABBCC" -> "#aabbcc", anything else -> null. */
  function hex(v) {
    if (typeof v !== "string" || !rgb(v)) return null;
    return "#" + rgb(v).split(", ").map((n) => Number(n).toString(16).padStart(2, "0")).join("");
  }
  /** 0-359 -> a strong colour of that hue, for the editor's slider. */
  function hueHex(h) {
    const f = (n) => {
      const k = (n + h / 30) % 12;
      const v = 0.5 - 0.4 * Math.max(-1, Math.min(k - 3, 9 - k, 1));
      return Math.round(v * 255).toString(16).padStart(2, "0");
    };
    return "#" + f(0) + f(8) + f(4);
  }
  /** The hue (0-359) of "#rrggbb", 0 when it has none. */
  function hexHue(v) {
    const c = rgb(v);
    if (!c) return 0;
    const [r, g, b] = c.split(",").map((n) => Number(n) / 255);
    const max = Math.max(r, g, b);
    const d = max - Math.min(r, g, b);
    if (!d) return 0;
    const h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
    return Math.round(h * 60 + 360) % 360;
  }
  function cleanSettings(t) {
    const out = {};
    if (!t || typeof t !== "object") return out;
    if (STYLE_NAMES.includes(t.style)) out.style = t.style;
    if (MODE_NAMES.includes(t.mode)) out.mode = t.mode;
    if (POSITIONS.includes(t.position)) out.position = t.position;
    if (INPUT_NAMES.includes(t.input)) out.input = t.input;
    if (THEMES.includes(t.theme)) out.theme = t.theme;
    for (const key of COLOR_KEYS) {
      if (hex(t[key])) out[key] = hex(t[key]);
    }
    if (t.textColor === "") out.textColor = "";
    if (typeof t.tabs === "boolean") out.tabs = t.tabs;
    if (typeof t.tabsMouse === "boolean") out.tabsMouse = t.tabsMouse;
    if (Array.isArray(t.tabList)) {
      const list = TAB_NAMES.filter((n) => t.tabList.includes(n));
      if (list.length) out.tabList = list;
    }
    for (const [key, [lo, hi]] of Object.entries(SETTING_RANGES)) {
      const v = Number(t[key]);
      if (!["number", "string"].includes(typeof t[key]) || t[key] === "" || !Number.isFinite(v)) continue;
      const c = Math.min(hi, Math.max(lo, v));
      out[key] = key === "scale" ? Math.round(c * 100) / 100 : Math.round(c);
    }
    return out;
  }

  return { MAX_INPUT: 256, charLen, cutChars, POSITIONS, THEMES, position, theme, rgb, escapeHtml, colorSegments, stripCodes, colorHtml, formatTemplate, resolveTemplate, matchSuggestions, paramOptions, paramKind, helpOptions, tameMarks, WEATHER, onColour, hex, hueHex, hexHue, cleanSettings, COLOR_KEYS, SETTING_RANGES, STYLE_NAMES, MODE_NAMES, TAB_NAMES, INPUT_NAMES };
});
