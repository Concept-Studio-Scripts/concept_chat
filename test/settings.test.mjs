// node --test test/settings.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";

const C = createRequire(import.meta.url)("../html/core.js");
const read = (p) => readFileSync(new URL("../" + p, import.meta.url), "utf8");

test("cleanSettings keeps known values and caps numbers", () => {
  const c = C.cleanSettings({ style: "neon", mode: "nope", position: "middle-left", tabs: "yes", tabsMouse: true, tabList: ["ooc", "all", "x"], scale: 9, fade: 0.4, rows: "12", width: 555, extra: 1 });
  assert.deepEqual(c, { style: "neon", position: "middle-left", tabsMouse: true, tabList: ["all", "ooc"], scale: 1.6, fade: 2, rows: 12, width: 555 });
  assert.deepEqual(C.cleanSettings({ input: "slim", opacity: -3 }), { input: "slim", opacity: 0 });
  assert.deepEqual(C.cleanSettings({ opacity: 0 }), { opacity: 0 });
  assert.deepEqual(C.cleanSettings({ input: "round", opacity: "72.6" }), { opacity: 73 });
  assert.deepEqual(C.cleanSettings(null), {});
  assert.deepEqual(C.cleanSettings({ rows: true, width: null, tabList: [] }), {});
});

test("colours are kept as #rrggbb, the theme by name", () => {
  assert.deepEqual(C.cleanSettings({ theme: "light", accent: "#ABC", nameColor: "red", cmdColor: "#ffbe1e", textColor: "" }), { theme: "light", accent: "#aabbcc", cmdColor: "#ffbe1e", textColor: "" });
  assert.deepEqual(C.cleanSettings({ theme: "pink", accent: [1, 2, 3] }), {});
  assert.equal(C.hueHex(0), "#e61919");
  assert.equal(C.hexHue(C.hueHex(200)), 200);
  assert.equal(C.hexHue("#808080"), 0);
});

test("the Lua and JS rules agree on ranges and names", () => {
  const lua = read("shared/settings.lua");
  for (const [key, [lo, hi]] of Object.entries(C.SETTING_RANGES)) assert.match(lua, new RegExp(`${key} = \\{ ${lo}, ${hi} \\}`));
  const util = read("shared/util.lua");
  for (const s of C.INPUT_NAMES) assert.match(lua, new RegExp(`CC.INPUTS = \\{[^}]*${s} = true`));
  for (const s of C.STYLE_NAMES) assert.match(util, new RegExp(`CC.STYLES = \\{[^}]*${s} = true`));
});

test("every locale has the editor texts", () => {
  const en = read("locales/en.lua").match(/editor = \{([\s\S]*?)\n    \},/)[1];
  const keys = [...en.matchAll(/^ {8}(\w+) = /gm)].map((m) => m[1]);
  assert.ok(keys.length > 20);
  for (const lang of ["de", "es", "fr", "hu", "it", "pl", "pt"]) {
    const body = read(`locales/${lang}.lua`).match(/editor = \{([\s\S]*?)\n    \},/)[1];
    for (const k of keys) assert.match(body, new RegExp(`^ {8}${k} = `, "m"), `${lang}.${k}`);
  }
});

test("the page loads the editor", () => {
  const html = read("html/index.html");
  assert.match(html, /editor\.css/);
  assert.ok(html.indexOf("chat.js") < html.indexOf("editor.js"));
});
