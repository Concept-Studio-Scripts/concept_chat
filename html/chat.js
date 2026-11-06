/* global GetParentResourceName, CCCore */
// The chat window. Lua sends { op, ... } messages (see client/main.lua); the same ops the default chat knows.
(() => {
  const C = CCCore;
  const cfg = { fadeMs: 9000, maxMessages: 100, text: { placeholder: "Say something or type / for commands", say: "SAY", command: "CMD" } };
  const STYLES = ["classic", "glass", "depth", "neon", "minimal"];
  const inGame = typeof GetParentResourceName === "function";
  const SPRING = "cubic-bezier(.16, 1.3, .32, 1)";
  const post = (name, data) =>
    inGame
      ? fetch(`https://${GetParentResourceName()}/${name}`, { method: "POST", headers: { "Content-Type": "application/json; charset=UTF-8" }, body: JSON.stringify(data || {}) }).catch(() => {})
      : Promise.resolve();
  const el = (tag, cls, text) => {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text !== undefined && text !== null) e.textContent = text;
    return e;
  };

  const root = el("div");
  root.id = "cc-chat";
  root.innerHTML =
    '<div class="cc-head"></div><div class="cc-box"><div class="cc-log"></div></div><div class="cc-more"></div>' + // SCROLL_MARK
    '<div class="cc-input"><span class="cc-mode"></span><input type="text" dir="auto" spellcheck="false" autocomplete="off"/>' +
    '<span class="cc-count"></span></div><div class="cc-sugg"></div>';
  document.body.appendChild(root);
  root.dataset.style = "classic";
  root.dataset.input = "classic";
  root.dataset.tab = "all";
  const log = root.querySelector(".cc-log");
  root.classList.add("empty"); // countTabs keeps this in step with the log
  const bar = root.querySelector(".cc-input");
  const input = bar.querySelector("input");
  const mode = bar.querySelector(".cc-mode");
  const count = bar.querySelector(".cc-count");
  const sugg = root.querySelector(".cc-sugg");
  const more = root.querySelector(".cc-more");
  const head = root.querySelector(".cc-head");
  const atBottom = () => log.scrollTop + log.clientHeight >= log.scrollHeight - 8;
  function toBottom() {
    log.scrollTop = log.scrollHeight;
    more.classList.remove("show");
  }
  function scrollLog(px) {
    log.scrollTop += px;
    if (atBottom()) more.classList.remove("show");
  }
  log.addEventListener("scroll", () => {
    if (atBottom()) more.classList.remove("show");
    queueDepth();
  });

  const suggestions = new Map(); // name -> { name, help, params }
  // the default chat's built-in templates; "default" is the plain row, used when a hook wraps a message
  const BUILTIN_DEFAULT = '<span class="cc-author"><span class="cc-name">{0}</span></span><span class="cc-text">{1}</span>';
  const BUILTIN = { default: 1, defaultAlt: 1, print: 1 };
  const templates = { default: BUILTIN_DEFAULT, defaultAlt: '<span class="cc-text">{0}</span>', print: '<span class="cc-print">{0}</span>' };
  // chat modes (the default chat's registerMode); Tab switches, "_global" is everyone
  const modes = [{ name: "_global", displayName: "", color: null }];
  let modeIndex = 0;
  const history = [];
  let histPos = -1;
  let open = false;
  let pick = 0;
  let optPick = 0; // the highlighted value of the argument being typed
  // values the chat knows by itself (client/main.lua sends them): players, items, vehicles
  const lists = { players: [], items: [], vehicles: [] };

  // messages

  function addMessage(msg) {
    if (typeof msg === "string") msg = { args: [msg] };
    if (!msg || typeof msg !== "object") return;
    const args = Array.isArray(msg.args) ? msg.args.map((a) => (a === null || a === undefined ? "" : C.tameMarks(String(a)))) : [];
    const row = el("div", "cc-row");

    if (msg.mode && msg.mode !== "_global") {
      const m = modes.find((x) => x.name === msg.mode);
      if (m) {
        const tag = el("span", "cc-tag", m.displayName);
        if (C.rgb(m.color)) {
          tag.style.setProperty("--a", C.rgb(m.color));
          tag.style.setProperty("--a-on", C.onColour(C.rgb(m.color)));
        }
        row.appendChild(tag);
      }
    }
    // a server that replaced the "default" template wants every plain message in it
    let tpl = C.resolveTemplate(msg, templates);
    if (!tpl && templates.default !== BUILTIN_DEFAULT) tpl = templates.default;
    if (tpl) {
      row.classList.add("tpl");
      const body = el("span", "cc-tplbody");
      body.innerHTML = C.formatTemplate(tpl, args, msg.params);
      row.appendChild(body);
    } else {
      const hasAuthor = args.length > 1 && args[0] !== "";
      if (hasAuthor) {
        const author = el("span", "cc-author");
        const name = el("span", "cc-name");
        name.innerHTML = C.colorHtml(args[0]);
        author.appendChild(name);
        const rgb = C.rgb(msg.color);
        if (rgb) {
          author.style.setProperty("--a", rgb);
          author.style.setProperty("--a-on", C.onColour(rgb)); // a light name colour gets dark text
        } else if (msg.player) {
          author.classList.add("player"); // the name tag colour from /editchat
        }
        row.appendChild(author);
      }
      const text = el("span", "cc-text");
      text.innerHTML = C.colorHtml(hasAuthor ? args.slice(1).join(" ") : args.join(" "));
      row.appendChild(text);
      if (!hasAuthor) {
        const rgb = C.rgb(msg.color);
        if (rgb) row.style.setProperty("--a", rgb);
        row.classList.add("system");
      }
    }

    row.dataset.ch = channelOf(msg, args);
    incoming.push(row);
    if (!flushQueued) {
      flushQueued = true;
      // once per frame (or 50 ms when the page draws no frames): a burst of messages costs one layout
      flushRaf = requestAnimationFrame(flush);
      flushTimer = setTimeout(flush, 50);
    }
  }

  // New rows wait here and go in together: the log is measured once, scrolled once, and only the
  // rows that will be on screen slide in. Reading the log's size after every row made a burst of
  // 50 messages lay the page out 50 times.
  const incoming = [];
  let flushQueued = false;
  let flushRaf = 0;
  let flushTimer = 0;
  const FADE_ROWS = 12; // the most rows that slide in at once (the log shows about eleven)

  function flush() {
    cancelAnimationFrame(flushRaf);
    clearTimeout(flushTimer);
    flushQueued = false;
    if (!incoming.length) return;
    const rows = incoming.splice(0, incoming.length);
    const stick = atBottom();
    // a flood only keeps the last maxMessages rows: the ones before never touch the page
    const keep = rows.slice(-cfg.maxMessages);
    const frag = document.createDocumentFragment();
    for (const row of keep) frag.appendChild(row);
    log.appendChild(frag);
    // the editor's sample rows do not count against the limit
    const real = [...log.children].filter((r) => !r.classList.contains("cc-sample"));
    let extra = real.length - cfg.maxMessages;
    for (let i = 0; extra-- > 0; i++) {
      clearTimeout(real[i]._fade);
      real[i].remove();
    }
    if (stick || !open) toBottom();
    else {
      more.textContent = "\u2193 " + (cfg.text.newMessages || "new messages");
      more.classList.add("show");
    }
    const now = keep.slice(-FADE_ROWS);
    for (const row of now) {
      row.animate([{ opacity: 0, transform: "translateX(-16px)" }, { opacity: 1, transform: "none" }], {
        duration: 320,
        easing: SPRING,
      });
    }
    for (const row of keep) row._fade = setTimeout(() => row.classList.add("old"), cfg.fadeMs);
    countTabs();
    queueDepth();
  }

  // tabs (Config.Tabs): every row is "ic" or "ooc", the tab hides the other kind with CSS

  const TABS = ["all", "ic", "ooc"];
  const tabs = { enabled: false, routeByTab: true, ooc: ["OOC", "LOOC", "(("], modes: [], current: "all", list: TABS };

  function channelOf(msg, args) {
    if (msg.ooc === true) return "ooc"; // sent from the OOC tab, tagged by the server
    if (msg.mode && tabs.modes.includes(msg.mode)) return "ooc";
    const first = String(args[0] || "").replace(/\^[0-9*_~r]/g, "").trim().toUpperCase();
    const text = String(args[1] || "").trim().toUpperCase();
    for (const word of tabs.ooc) {
      const w = String(word).toUpperCase();
      if (w && (first.startsWith(w) || text.startsWith(w))) return "ooc";
    }
    return "ic";
  }

  function setTab(name) {
    tabs.current = tabs.list.includes(name) ? name : tabs.list[0];
    root.dataset.tab = tabs.enabled ? tabs.current : "all";
    for (const b of head.children) b.classList.toggle("on", b.dataset.tab === tabs.current);
    if (open) input.placeholder = placeholder();
    toBottom();
    queueDepth();
  }

  // the OOC tab writes OOC, so the empty box says so
  function writesOoc() {
    return tabs.enabled && tabs.routeByTab && tabs.current === "ooc";
  }

  function placeholder() {
    return writesOoc() ? cfg.text.placeholderOoc || "OOC: " + cfg.text.placeholder : cfg.text.placeholder;
  }

  function nextTab(back) {
    const list = tabs.list;
    const i = list.indexOf(tabs.current);
    setTab(list[(i + (back ? list.length - 1 : 1)) % list.length]);
  }

  function buildTabs() {
    head.textContent = "";
    root.classList.toggle("tabs", tabs.enabled);
    for (const name of tabs.list) {
      const b = el("span", "cc-tab", (cfg.text.tabs && cfg.text.tabs[name]) || name.toUpperCase());
      b.dataset.tab = name;
      b.appendChild(el("i"));
      b.addEventListener("mousedown", (e) => {
        e.preventDefault();
        setTab(name);
      });
      head.appendChild(b);
    }
    setTab(tabs.current);
    countTabs();
  }

  function countTabs() {
    root.classList.toggle("empty", !log.children.length); // a styled panel with no rows is not drawn
    if (!tabs.enabled) return;
    let ooc = 0;
    for (const row of log.children) if (row.dataset.ch === "ooc") ooc++;
    const n = { all: log.children.length, ic: log.children.length - ooc, ooc };
    for (const b of head.children) b.lastChild.textContent = n[b.dataset.tab];
  }

  // style "depth": the top rows of what is on screen get d1 (smallest) to d4, once per frame at most

  let depthQueued = false;
  function queueDepth() {
    if (depthQueued || root.dataset.style !== "depth") return;
    depthQueued = true;
    requestAnimationFrame(depth);
  }

  function depth() {
    depthQueued = false;
    for (const row of log.querySelectorAll(".d1, .d2, .d3, .d4")) row.classList.remove("d1", "d2", "d3", "d4");
    if (root.dataset.style !== "depth" || log.scrollHeight <= log.clientHeight + 4) return;
    const top = log.scrollTop;
    let n = 0;
    for (const row of log.children) {
      if (n > 3) break;
      if (!row.offsetHeight || row.offsetTop + row.offsetHeight <= top) continue;
      row.classList.add("d" + ++n);
    }
  }

  function setStyle(name) {
    root.dataset.style = STYLES.includes(name) ? name : "classic";
    queueDepth();
    if (root.dataset.style !== "depth") depth();
  }

  // suggestions

  // the suggestions as an array, rebuilt only when one is added or removed (not on every key typed)
  let suggCache = null;
  const suggestionList = () => suggCache || (suggCache = [...suggestions.values()]);

  function addSuggestion(s) {
    suggCache = null;
    if (!s || typeof s.name !== "string") return;
    const name = s.name.startsWith("/") ? s.name : "/" + s.name;
    const old = suggestions.get(name);
    const params = Array.isArray(s.params) ? s.params.filter((p) => p && p.name).slice(0, 12) : [];
    // a bare refresh must not wipe help text another resource added
    if (old && !s.help && !params.length) return;
    // the command list (auto) never replaces what a script said about its own command
    if (old && s.auto && !old.auto) return;
    suggestions.set(name, { name, help: s.help ? String(s.help) : "", params, auto: !!s.auto });
  }

  function renderSuggestions() {
    const { list, param, options } = C.matchSuggestions(input.value, suggestionList(), 6, lists);
    sugg.textContent = "";
    pick = Math.min(pick, Math.max(0, list.length - 1));
    optPick = Math.min(optPick, Math.max(0, options.length - 1));
    list.forEach((s, i) => {
      const row = el("div", "cc-s" + (i === pick ? " on" : ""));
      const top = el("div", "cc-s-top");
      top.appendChild(el("b", null, s.name));
      // a param named "a|b|c" shows as one tag; its values come below
      s.params.forEach((p, j) => top.appendChild(el("span", "cc-p" + (j === param ? " now" : ""), String(p.name).replace(/\|/g, " / "))));
      row.appendChild(top);
      const chosen = options[optPick];
      const help = chosen && chosen.label ? chosen.label : param >= 0 && s.params[param]?.help ? s.params[param].help : s.help;
      if (help) row.appendChild(el("div", "cc-s-help", help));
      if (options.length) {
        const opts = el("div", "cc-opts");
        options.forEach((o, k) => {
          const chip = el("span", "cc-o" + (k === optPick ? " on" : ""), o.value);
          // a player's name, an item's label: next to the value when it says more
          if (o.label && o.label.toLowerCase() !== o.value.toLowerCase()) chip.appendChild(el("i", null, o.label));
          chip.addEventListener("mousedown", (e) => {
            e.preventDefault();
            e.stopPropagation();
            completeOption(o);
          });
          opts.appendChild(chip);
        });
        row.appendChild(opts);
      }
      row.addEventListener("mousedown", (e) => {
        e.preventDefault();
        if (param < 0) complete(s);
      });
      sugg.appendChild(row);
    });
    sugg.classList.toggle("has", list.length > 0);
    return { list, options };
  }

  function complete(s) {
    input.value = s.name + " ";
    update();
    input.focus();
  }

  // the word being typed becomes the picked value, then a space for the next argument
  function completeOption(o) {
    const parts = input.value.split(" ");
    parts[parts.length - 1] = o.value;
    input.value = parts.join(" ") + " ";
    optPick = 0;
    update();
    input.focus();
  }

  function update() {
    const isCmd = input.value.startsWith("/");
    const m = modes[modeIndex] || modes[0];
    mode.textContent = isCmd ? cfg.text.command : m.name === "_global" ? cfg.text.say : m.displayName;
    const rgb = !isCmd && m.name !== "_global" && C.rgb(m.color);
    if (rgb) {
      mode.style.setProperty("--c", rgb);
      mode.style.setProperty("--c-on", C.onColour(rgb));
    } else {
      mode.style.removeProperty("--c");
      mode.style.removeProperty("--c-on");
    }
    bar.classList.toggle("cmd", isCmd);
    const left = C.MAX_INPUT - C.charLen(input.value);
    count.textContent = left <= 40 ? String(left) : "";
    renderSuggestions();
  }

  // open / close

  function setOpen(v) {
    if (v === open) {
      if (v) keepFocus();
      return;
    }
    open = v;
    root.classList.toggle("open", v);
    queueDepth();
    if (v) {
      input.value = "";
      input.placeholder = placeholder();
      histPos = -1;
      pick = 0;
      update();
      bar.animate([{ opacity: 0, transform: "translateY(-8px)" }, { opacity: 1, transform: "none" }], {
        duration: 260,
        easing: SPRING,
      });
      toBottom();
      // the page can get the keyboard a moment after SetNuiFocus, so try a few times
      for (const ms of [0, 60, 200, 500]) setTimeout(keepFocus, ms);
    } else {
      input.blur();
      sugg.textContent = "";
      sugg.classList.remove("has");
      toBottom();
    }
  }

  function remember(text) {
    if (!text) return;
    if (history[0] !== text) history.unshift(text);
    history.length = Math.min(history.length, 50);
  }

  // Alt-Tab (or a click on the log) takes the caret out of the box while the chat stays open:
  // put it back, so typing just goes on.
  function keepFocus() {
    if (open && document.activeElement !== input) input.focus({ preventScroll: true });
  }
  window.addEventListener("focus", keepFocus);
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden) keepFocus();
  });
  input.addEventListener("blur", () => setTimeout(keepFocus, 0));

  function submit() {
    const text = input.value.trim();
    remember(text);
    setOpen(false);
    post("chatSubmit", { text, mode: (modes[modeIndex] || modes[0]).name, tab: writesOoc() ? "ooc" : tabs.current });
  }

  input.addEventListener("input", () => {
    // the limit is in characters like the server, so an emoji counts as one
    if (C.charLen(input.value) > C.MAX_INPUT) input.value = C.cutChars(input.value, C.MAX_INPUT);
    pick = 0;
    optPick = 0;
    histPos = -1;
    update();
  });

  input.addEventListener("keydown", (e) => {
    if (e.isComposing || e.keyCode === 229) return;
    const shown = sugg.classList.contains("has") ? C.matchSuggestions(input.value, suggestionList(), 6, lists) : null;
    const list = shown ? shown.list : [];
    const options = shown ? shown.options : [];
    if (e.key === "Enter") {
      e.preventDefault();
      submit();
    } else if (e.key === "Escape") {
      e.preventDefault();
      setOpen(false);
      post("chatSubmit", { text: "" });
    } else if (e.key === "Tab") {
      e.preventDefault();
      // Ctrl+Tab, or Tab on an empty box when there are no chat modes: the next tab
      if (tabs.enabled && (e.ctrlKey || (!input.value && modes.length < 2))) nextTab(e.shiftKey);
      else if (options.length) completeOption(options[optPick] || options[0]);
      else if (list[pick] && !input.value.includes(" ")) complete(list[pick]);
      else if (!input.value.startsWith("/") && modes.length > 1) {
        // the next chat mode
        modeIndex = (modeIndex + (e.shiftKey ? modes.length - 1 : 1)) % modes.length;
        update();
      }
    } else if (e.key === "ArrowUp" || e.key === "ArrowDown") {
      e.preventDefault();
      const dir = e.key === "ArrowUp" ? 1 : -1;
      if (options.length > 1 && histPos < 0) {
        optPick = (optPick - dir + options.length) % options.length;
        renderSuggestions();
        return;
      }
      if (list.length > 1 && !input.value.includes(" ") && histPos < 0) {
        pick = (pick - dir + list.length) % list.length;
        renderSuggestions();
        return;
      }
      const next = histPos + dir;
      if (next < -1 || next >= history.length) return;
      histPos = next;
      input.value = histPos < 0 ? "" : history[histPos];
      update();
    } else if (e.key === "PageUp") {
      scrollLog(-log.clientHeight * 0.8);
    } else if (e.key === "PageDown") {
      scrollLog(log.clientHeight * 0.8);
    } else if (e.key === "End" && e.ctrlKey) {
      toBottom();
    }
  });

  function applyConfig(m) {
    if (m.scale > 0) userScale = Math.min(2, Math.max(0.6, m.scale));
    const doc = document.documentElement;
    root.dataset.pos = C.position(m.position);
    if (m.fadeMs > 0) cfg.fadeMs = m.fadeMs;
    if (m.maxMessages > 0) cfg.maxMessages = Math.min(500, m.maxMessages);
    if (m.text) Object.assign(cfg.text, m.text);
    if (m.tabs && typeof m.tabs === "object") {
      tabs.enabled = !!m.tabs.enabled;
      if (Array.isArray(m.tabs.ooc)) tabs.ooc = m.tabs.ooc.map(String);
      if (Array.isArray(m.tabs.modes)) tabs.modes = m.tabs.modes.map(String);
      tabs.routeByTab = m.tabs.routeByTab !== false;
      for (const row of log.children) row.dataset.ch = row.dataset.ch || "ic";
      buildTabs();
    }
  }

  // /editchat's settings (shared/settings.lua): the server's, then the player's, or the editor's preview
  function applySettings(s) {
    if (!s || typeof s !== "object") return;
    const doc = document.documentElement;
    setStyle(s.style);
    // the chat's own theme and colours, nothing from concept_ui
    doc.dataset.theme = C.theme(s.theme);
    doc.dataset.ink = doc.dataset.theme === "light" ? "dark" : "light";
    const accent = C.rgb(s.accent) || "0, 85, 196";
    const name = C.rgb(s.nameColor) || accent;
    const cmd = C.rgb(s.cmdColor) || "255, 190, 30";
    doc.style.setProperty("--cc-accent", accent);
    doc.style.setProperty("--cc-on-accent", C.onColour(accent));
    doc.style.setProperty("--cc-name", name);
    doc.style.setProperty("--cc-on-name", C.onColour(name));
    doc.style.setProperty("--cc-warning", cmd);
    doc.style.setProperty("--cc-on-warning", C.onColour(cmd));
    if (C.rgb(s.textColor)) doc.style.setProperty("--cc-text", s.textColor);
    else doc.style.removeProperty("--cc-text");
    root.dataset.mode = ["fade", "always", "hidden"].includes(s.mode) ? s.mode : "fade";
    if (s.position) root.dataset.pos = C.position(s.position);
    if (s.fade > 0) cfg.fadeMs = s.fade * 1000;
    if (s.rows > 0) doc.style.setProperty("--cc-rows", s.rows);
    if (s.width > 0) doc.style.setProperty("--cc-width", s.width);
    root.dataset.input = C.INPUT_NAMES.includes(s.input) ? s.input : "classic";
    // 100 = each style's own background, lower lets the game show through
    const op = typeof s.opacity === "number" ? s.opacity / 100 : 1;
    root.style.setProperty("--cc-op", op);
    root.classList.toggle("bare", op === 0); // 0: no panel at all, only the text and the style's line
    chatScale = s.scale > 0 ? s.scale : 1;
    applyScale();
    const list = TABS.filter((t) => Array.isArray(s.tabList) && s.tabList.includes(t));
    tabs.list = list.length ? list : TABS;
    tabs.enabled = !!s.tabs;
    buildTabs();
    queueDepth();
  }

  // The chat is drawn for 1920x1080. --cc-scale is Config.Scale times how big the screen is next to that,
  // so other resolutions look alike. The page gets a resize event when the resolution changes.
  // BASE_SIZE: the size at 1080p. SCREEN_CURVE below 1 grows it gently: 1440p ~1.07, 4K ~1.36, 900p ~0.76.
  const BASE_SIZE = 0.9;
  const SCREEN_CURVE = 0.6;
  let userScale = 1;
  let chatScale = 1; // /editchat's size, on top of the theme's
  function applyScale() {
    const ratio = Math.min(innerWidth / 1920, innerHeight / 1080);
    const screen = Math.min(2, Math.max(0.5, BASE_SIZE * Math.pow(ratio, SCREEN_CURVE)));
    document.documentElement.style.setProperty("--cc-scale", (userScale * chatScale * screen).toFixed(3));
  }
  addEventListener("resize", () => {
    applyScale();
    queueDepth();
  });
  applyScale();

  // chat_theme from other resources: their stylesheet goes in as a <link>, their templates get registered
  function addChatTheme(m) {
    if (typeof m.css === "string" && m.css.startsWith("nui://") && !document.querySelector(`link[href="${CSS.escape(m.css)}"]`)) {
      const link = document.createElement("link");
      link.rel = "stylesheet";
      link.href = m.css;
      document.head.appendChild(link);
    }
    // A theme's own "default", "defaultAlt" and "print" are skipped: qbx_chat_theme and esx_chat_theme ship
    // a "default" made for the old chat, and taking it put every message in their markup without our name tag.
    // A script that really wants a new default still can with chat:addTemplate.
    if (m.templates && typeof m.templates === "object") {
      for (const [id, html] of Object.entries(m.templates)) {
        if (typeof html === "string" && !(id in BUILTIN)) templates[id] = html;
      }
    }
  }

  // /cchattest reads what the page shows; "remember" puts a line in the history like Enter would
  function selftest(m) {
    if (m.what === "remember") remember(String(m.text || ""));
    flush(); // (messages still waiting for the next frame count too)
    const rows = log.querySelectorAll(".cc-row");
    const last = rows[rows.length - 1];
    const tag = last && last.querySelector(".cc-tag");
    post("selftestProbe", {
      n: m.n,
      rows: rows.length,
      lastText: last ? last.textContent : "",
      recent: [...rows].slice(-8).map((r) => r.textContent),
      lastHasElement: !!(last && last.querySelector("img, script, iframe")),
      lastTag: tag ? tag.textContent : "",
      suggestions: [...suggestions.keys()],
      modes: modes.map((x) => x.name),
      templates: Object.keys(templates),
      history: history.slice(0, 3),
      open,
      hidden: root.classList.contains("hide"),
      mode: root.dataset.mode || "",
      theme: document.documentElement.dataset.theme || "",
      style: root.dataset.style || "",
      tab: root.dataset.tab || "",
    });
  }

  window.addEventListener("message", (e) => {
    const m = e.data;
    if (!m || typeof m !== "object") return;
    switch (m.op) {
      case "config":
        if (typeof m.locale === "string" && /^[a-z]{2}$/.test(m.locale)) document.documentElement.lang = m.locale;
        applyConfig(m);
        break;
      case "style":
        setStyle(m.style);
        break;
      case "settings":
        applySettings(m.settings);
        root.dataset.pos = C.position(m.position);
        break;
      case "editor":
        if (window.CCEditor) window.CCEditor.handle(m);
        break;
      case "position":
        root.dataset.pos = C.position(m.position);
        break;
      case "hidden":
        root.classList.toggle("hide", !!m.hidden);
        break;
      case "chatTheme":
        addChatTheme(m);
        break;
      case "message":
        addMessage(m.msg);
        break;
      case "open":
        setOpen(true);
        break;
      case "scroll":
        if (open) scrollLog(m.dir * 33 * 3);
        break;
      case "ping": // WATCHDOG_MARK: Lua checks that the page is alive
        post("pong", { id: m.id });
        break;
      case "reset":
        location.reload();
        break;
      case "refocus":
        keepFocus();
        break;
      case "close":
        setOpen(false);
        break;
      case "clear":
        incoming.length = 0; // (a message that came just before the clear goes too)
        for (const row of log.children) clearTimeout(row._fade);
        log.textContent = "";
        countTabs();
        break;
      case "suggestions":
        for (const s of m.list || []) addSuggestion(s);
        if (open) update();
        break;
      case "lists":
        for (const k of ["players", "items", "vehicles"]) if (Array.isArray(m[k])) lists[k] = m[k];
        if (typeof m.weather === "boolean") lists.weather = m.weather;
        if (open) update();
        break;
      case "removeSuggestion":
        suggestions.delete(String(m.name).startsWith("/") ? m.name : "/" + m.name);
        suggCache = null;
        if (open) update();
        break;
      case "template":
        if (typeof m.id === "string" && typeof m.html === "string") templates[m.id] = m.html;
        break;
      case "addMode": {
        const md = m.mode;
        if (!md || typeof md.name !== "string" || md.name === "_global") break;
        const i = modes.findIndex((x) => x.name === md.name);
        const entry = { name: md.name, displayName: String(md.displayName || md.name), color: md.color || null };
        if (i >= 0) modes[i] = entry;
        else modes.push(entry);
        if (open) update();
        break;
      }
      case "removeMode": {
        const i = modes.findIndex((x) => x.name === m.name);
        if (i > 0) {
          // keep the picked mode by name: removing one before it must not move the pick to the next one
          const picked = (modes[modeIndex] || modes[0]).name;
          modes.splice(i, 1);
          modeIndex = Math.max(0, modes.findIndex((x) => x.name === picked));
          if (open) update();
        }
        break;
      }
      case "mode":
        root.dataset.mode = ["fade", "always", "hidden"].includes(m.mode) ? m.mode : "fade";
        break;
      case "enabled":
        root.classList.toggle("on", !!m.enabled);
        break;
      case "selftest":
        selftest(m);
        break;
    }
  });

  // for editor.js: the preview runs on the real chat
  window.CCChat = {
    applySettings,
    post,
    el,
    root,
    preview(on, text) {
      root.classList.toggle("preview", on);
      root.classList.toggle("open", on || open);
      if (on) input.placeholder = cfg.text.placeholder;
      for (const row of log.querySelectorAll(".cc-sample")) row.remove();
      if (on) {
        const said = [["Sam", text || "This is how your chat looks."], ["OOC Alex", "(( brb ))"], ["Mia", "See you at the garage"]];
        for (const [name, t] of said) {
          addMessage({ args: [name, t] });
        }
        // marked before they land, so they never push real messages out of the list
        for (const row of incoming.slice(-said.length)) row.classList.add("cc-sample");
        flush();
        toBottom();
      }
      countTabs();
      queueDepth();
    },
  };

  post("ready");
})();
