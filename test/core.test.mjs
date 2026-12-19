// node --test test/core.test.mjs
import { test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";

const C = createRequire(import.meta.url)("../html/core.js");
const read = (p) => readFileSync(new URL("../" + p, import.meta.url), "utf8");

test("every setting in config.lua is in the config reference", () => {
  const keys = new Set([...read("config.lua").matchAll(/^Config\.(\w+)/gm)].map((m) => m[1]));
  assert.ok(keys.size > 20);
  for (const doc of ["docs/CONFIG.md", "docs/guide.md"]) {
    const text = read(doc);
    for (const key of keys) assert.ok(text.includes(`| \`Config.${key}\` |`), `${doc}: Config.${key}`);
  }
});

test("positions and themes fall back", () => {
  assert.equal(C.position("middle-left"), "middle-left");
  assert.equal(C.position("nope"), "top-left");
  assert.equal(C.theme("midnight"), "midnight");
  assert.equal(C.theme(undefined), "default");
});

test("rgb takes hex and arrays", () => {
  assert.equal(C.rgb("#0055c4"), "0, 85, 196");
  assert.equal(C.rgb([0, 85, 196]), "0, 85, 196");
  assert.equal(C.rgb("blue"), null);
});

test("colour codes become spans, text is escaped", () => {
  assert.equal(C.colorHtml("^1red^r plain"), '<span class="c1">red</span> plain');
  assert.equal(C.colorHtml("<img src=x onerror=alert(1)>"), "&lt;img src=x onerror=alert(1)&gt;");
  assert.equal(C.colorHtml("^*bold"), '<span class="b">bold</span>');
  assert.equal(C.colorHtml("50^ off"), "50^ off");
  assert.equal(C.colorHtml("^_under^r ^~gone^r ^=both"), '<span class="u">under</span> <span class="s">gone</span> <span class="u s">both</span>');
});

test("templates: args, params, @id and @default", () => {
  const templates = { default: "<i>{0}</i>: {1}", box: '<div class="box">{0}</div>' };
  assert.equal(C.formatTemplate("<b>{0}</b>: {1}", ["Bob", "<script>"]), "<b>Bob</b>: &lt;script&gt;");
  assert.equal(C.formatTemplate("{who} paid {0}", ["$5"], { who: "<Bob>" }), "&lt;Bob&gt; paid $5");
  assert.equal(C.resolveTemplate({ template: "@box" }, templates), '<div class="box">{0}</div>');
  assert.equal(C.resolveTemplate({ template: '<b class="x">@default</b>' }, templates), '<b class="x"><i>{0}</i>: {1}</b>');
  assert.equal(C.resolveTemplate({ templateId: "default" }, templates), null);
});

test("command suggestions", () => {
  const list = [{ name: "/givecash", params: [{ name: "id" }, { name: "amount" }] }, { name: "/give", params: [] }, { name: "/me", params: [] }];
  assert.deepEqual(C.matchSuggestions("/gi", list).list.map((s) => s.name), ["/give", "/givecash"]);
  assert.deepEqual(C.matchSuggestions("hello", list).list, []);
  assert.equal(C.matchSuggestions("/givecash 12 ", list).param, 1);
});

test("argument values: options, a|b|c names, filtering", () => {
  const list = [{ name: "/fhfake", params: [{ name: "spot", options: ["dealer", { value: "workshop", label: "The workshop" }, "fence", "two words", "dealer"] }] }, { name: "/mode", params: [{ name: "on|off" }] }];
  assert.deepEqual(C.paramOptions(list[0].params[0]).map((o) => o.value), ["dealer", "workshop", "fence"]);
  assert.equal(C.paramOptions(list[0].params[0])[1].label, "The workshop");
  assert.deepEqual(C.matchSuggestions("/fhfake ", list).options.map((o) => o.value), ["dealer", "workshop", "fence"]);
  assert.deepEqual(C.matchSuggestions("/fhfake FE", list).options.map((o) => o.value), ["fence"]);
  assert.deepEqual(C.matchSuggestions("/fhfake fence", list).options, []);
  assert.deepEqual(C.matchSuggestions("/mode o", list).options.map((o) => o.value), ["on", "off"]);
  assert.deepEqual(C.matchSuggestions("/fhfake dealer x", list).options, []);
  assert.deepEqual(C.paramOptions({ name: "id" }), []);
});

test("values the chat works out: players, items, vehicles, weather, help text", () => {
  const lists = { players: [{ value: "3", label: "John Reed" }, { value: "12", label: "Anna Kovacs" }], items: [{ value: "water", label: "Water" }, { value: "bread", label: "Bread" }], vehicles: ["adder", "t20"] };
  const list = [
    { name: "/giveitem", params: [{ name: "target", help: "(type: playerId)" }, { name: "item", help: "(type: string)" }] },
    { name: "/car", params: [{ name: "model", help: "Car model" }] },
    { name: "/weather", params: [{ name: "weather" }] },
    { name: "/zone", params: [{ name: "zoneType", help: "poly, box, sphere" }] },
    { name: "/hud", params: [{ name: "action", help: "on | off | stress next" }] },
    { name: "/time", params: [{ name: "hour", help: "Hour 0-23" }] },
  ];
  const vals = (t, l = lists) => C.matchSuggestions(t, list, 6, l).options.map((o) => o.value);
  assert.deepEqual(vals("/giveitem "), ["3", "12"]);
  assert.deepEqual(vals("/giveitem ann"), ["12"]);
  assert.deepEqual(vals("/giveitem 3 w"), ["water"]);
  assert.deepEqual(vals("/car t"), ["t20"]);
  assert.ok(vals("/weather ext").includes("EXTRASUNNY"));
  assert.deepEqual(vals("/weather ", { weather: false }), []);
  assert.deepEqual(vals("/zone "), ["poly", "box", "sphere"]);
  assert.deepEqual(vals("/hud "), ["on", "off"]);
  assert.deepEqual(vals("/time "), []);
  assert.deepEqual(vals("/giveitem ", {}), []);
  assert.equal(C.paramKind({ name: "id", help: "Locker number" }), null);
  assert.equal(C.helpOptions("Hello, this is a sentence, sure").length, 0);
});

test("stacked accent marks are cut to three, normal accents stay", () => {
  assert.equal(C.tameMarks("Z" + "́".repeat(40)), "Z" + "́".repeat(3));
  assert.equal(C.tameMarks("Árvíztűrő Việt"), "Árvíztűrő Việt");
  assert.equal(C.tameMarks("กี้"), "กี้");
});

test("the chat takes the caret back while it is open", () => {
  const js = read("html/chat.js");
  assert.ok(js.includes('window.addEventListener("focus", keepFocus)'));
  assert.ok(js.includes('case "refocus"'));
  assert.ok(read("client/main.lua").includes("send('refocus')"));
});

test("manifest stands in for the default chat", () => {
  const m = read("fxmanifest.lua");
  assert.match(m, /provide 'chat'/);
  assert.match(m, /concept_chat 'yes'/);
  assert.doesNotMatch(m, /tests\//);
});

test("every op the client sends is handled by the page", () => {
  const ops = new Set([...read("client/main.lua").matchAll(/send\('([A-Za-z]+)'/g)].map((m) => m[1]));
  ops.add("open").add("close");
  const page = read("html/chat.js");
  for (const op of ops) assert.ok(page.includes(`case "${op}"`), "op " + op);
});

test("only the glass and depth styles use blur", () => {
  for (const line of read("html/chat.css").split("\n")) {
    if (/blur\(/.test(line)) assert.match(line, /data-style="(glass|depth)"|^\s/, line);
  }
});

const MIXED = "Árvíztűrő tükörfúrógép ő ű ñ ß ł ş Привет Γειά مرحبا שלום 你好世界 สวัสดี 👍 👨‍👩‍👧 e\u0301 " + "a".repeat(300);

test("unicode text survives escaping and colour codes", () => {
  assert.equal(C.escapeHtml(MIXED), MIXED);
  assert.equal(C.escapeHtml(`<b>x</b> & "q"`), "&lt;b&gt;x&lt;/b&gt; &amp; &quot;q&quot;");
  assert.ok(C.colorHtml("^1" + MIXED).includes(MIXED));
});

test("input limit counts characters like the server", () => {
  assert.equal(C.charLen("👍ő"), 2);
  const cut = C.cutChars("👍".repeat(300), C.MAX_INPUT);
  assert.equal(C.charLen(cut), 256);
  assert.ok(!/[\uD800-\uDBFF]$/.test(cut));
  assert.equal(C.cutChars("abc", 5), "abc");
});

test("Enter is ignored while an IME is composing", () => {
  assert.ok(read("html/chat.js").includes("e.isComposing || e.keyCode === 229"));
});

test("every page script parses", () => {
  for (const f of ["html/core.js", "html/chat.js"]) assert.doesNotThrow(() => new Function(read(f)), f);
});

test("text on a fill and on the panel follows the real colour", () => {
  assert.equal(C.onColour("245, 197, 24"), "17, 19, 27");
  assert.equal(C.onColour("0, 85, 196"), "255, 255, 255");
});

test("review fixes: templates, help choices, spaces, long option lists", () => {
  const templates = { default: "<i>{0}</i>: {1}", box: '<div class="box">{0}</div>' };
  // a hook wrapper with markup after the default row keeps that markup
  assert.equal(C.resolveTemplate({ template: "@default <small>{time}</small>" }, templates), "<i>{0}</i>: {1} <small>{time}</small>");
  assert.equal(C.resolveTemplate({ template: "@box" }, templates), '<div class="box">{0}</div>');
  // accented one-word choices count
  assert.deepEqual(C.helpOptions("été | hiver"), ["été", "hiver"]);
  assert.deepEqual(C.helpOptions("Hello, this is a sentence, sure"), []);
  // two spaces still mean the second argument
  const list = [{ name: "/give", params: [{ name: "target" }, { name: "item", options: ["lockpick", "water"] }] }];
  assert.equal(C.matchSuggestions("/give  3 ", list).param, 1);
  // more than 50 explicit options: a match past the 50th is still found
  const many = Array.from({ length: 80 }, (_, i) => "opt" + i);
  const big = [{ name: "/pick", params: [{ name: "what", options: many }] }];
  assert.ok(C.matchSuggestions("/pick opt7", big).options.some((o) => o.value === "opt79"));
});
