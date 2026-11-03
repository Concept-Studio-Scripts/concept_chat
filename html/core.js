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
    if (tpl.startsWith("@")) tpl = templates[tpl.slice(1)] || templates.default;
    return tpl.replace(/@default/g, templates.default);
  }

  /** The values one argument takes: param.options (strings or { value, label }), or a name like "dealer|workshop|fence".
   *  Values with spaces are left out: the command would get them as two arguments. */
  function paramOptions(p) {
    if (!p || typeof p !== "object") return [];
    let raw = Array.isArray(p.options) ? p.options : null;
    if (!raw && typeof p.name === "string" && p.name.includes("|")) raw = p.name.split("|");
    if (!raw) return [];
    const out = [];
    for (const o of raw) {
      const value = String(o && typeof o === "object" ? o.value ?? "" : o ?? "").trim();
      if (!value || /\s/.test(value) || out.some((x) => x.value === value)) continue;
      const label = o && typeof o === "object" && o.label != null ? String(o.label) : "";
      out.push({ value, label });
      if (out.length >= 30) break;
    }
    return out;
  }

  /** Command suggestions for what is typed. Returns { list, param, options, word }: param is the argument being typed,
   *  options its values that start with what is typed so far (word). */
  function matchSuggestions(input, suggestions, max = 6) {
    const text = String(input || "");
    const none = { list: [], param: -1, options: [], word: "" };
    if (!text.startsWith("/")) return none;
    const parts = text.split(" ");
    const word = parts[0].toLowerCase();
    const typedArgs = parts.length - 1;
    if (typedArgs > 0) {
      const exact = suggestions.find((s) => s.name.toLowerCase() === word);
      if (!exact) return none;
      const param = typedArgs - 1;
      const cur = parts[parts.length - 1];
      const low = cur.toLowerCase();
      const options = paramOptions(exact.params[param]).filter((o) => o.value.toLowerCase().startsWith(low) && o.value !== cur);
      return { list: [exact], param, options, word: cur };
    }
    const list = suggestions.filter((s) => s.name.toLowerCase().startsWith(word));
    list.sort((a, b) => a.name.length - b.name.length || a.name.localeCompare(b.name));
    return { list: list.slice(0, max), param: -1, options: [], word: "" };
  }

  return { MAX_INPUT: 256, charLen, cutChars, POSITIONS, THEMES, position, theme, rgb, escapeHtml, colorSegments, colorHtml, formatTemplate, resolveTemplate, matchSuggestions, paramOptions, tameMarks };
});
