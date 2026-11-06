/* global CCCore, CCChat */
// /editchat: the settings panel on the right, like concept_ui's /editui. Every change shows on the real chat
// at once; Lua only hears about it on Save or Cancel (client/editor.lua).
(() => {
  const C = CCCore;
  const { el, post } = CCChat;
  const panel = el("div");
  panel.id = "cc-editor";
  document.body.appendChild(panel);

  // quick picks: main colour and name tag together
  const PRESETS = ["#0055c4", "#e11d48", "#16a34a", "#7c3aed", "#ea580c", "#0d9488", "#db2777", "#64748b"];
  const LOOK_KEYS = ["theme", ...C.COLOR_KEYS];

  let state = null; // { settings, base, start, admin, personal, text }
  const t = (key, fallback) => (state.text && state.text[key]) || fallback;

  function section(label, body) {
    const s = el("div", "cc-ed-sec");
    s.appendChild(el("div", "cc-ed-label", label));
    s.appendChild(body);
    return s;
  }

  function chips(values, isOn, onPick, label) {
    const row = el("div", "cc-ed-chips");
    for (const v of values) {
      const b = el("button", "cc-ed-chip", label ? label(v) : v);
      b.classList.toggle("on", isOn(v));
      b.addEventListener("click", () => onPick(v));
      row.appendChild(b);
    }
    return row;
  }

  function slider(key, step, unit) {
    const [lo, hi] = C.SETTING_RANGES[key];
    const row = el("div", "cc-ed-slider");
    const input = el("input");
    Object.assign(input, { type: "range", min: lo, max: hi, step, value: state.settings[key] });
    const out = el("span", "cc-ed-value");
    const show = () => (out.textContent = key === "scale" ? Math.round(input.value * 100) + "%" : input.value + unit);
    show();
    input.addEventListener("input", show);
    // the chat resizes on release, so the slider does not jump under the mouse
    input.addEventListener("change", () => set({ [key]: Number(input.value) }));
    row.append(input, out);
    return row;
  }

  // one colour: a swatch, a hue slider and the hex code. canClear: an empty code means the theme's colour
  function colour(key, canClear) {
    const value = state.settings[key] || "";
    const row = el("div", "cc-ed-colour");
    const swatch = el("span", "cc-ed-swatch");
    swatch.style.background = value || "var(--cc-text)";
    const hue = el("input");
    Object.assign(hue, { type: "range", min: 0, max: 359, step: 1, value: C.hexHue(value) });
    hue.addEventListener("input", () => (swatch.style.background = C.hueHex(Number(hue.value))));
    hue.addEventListener("change", () => set({ [key]: C.hueHex(Number(hue.value)) }));
    const code = el("input", "cc-ed-hex");
    Object.assign(code, { type: "text", maxLength: 7, spellcheck: false, value, placeholder: canClear ? t("themeText", "Theme") : "#rrggbb" });
    // a typed code updates in place: rebuilding here would eat the click on Save or Cancel that caused the change
    code.addEventListener("change", () => {
      const v = code.value.trim();
      const next = canClear && v === "" ? "" : C.hex(v);
      if (next === null || next === undefined || next === false) { code.value = value; return; }
      code.value = next;
      swatch.style.background = next || "var(--cc-text)";
      if (next) hue.value = C.hexHue(next);
      set({ [key]: next }, true);
    });
    row.append(swatch, hue, code);
    return row;
  }

  function presets() {
    const row = el("div", "cc-ed-chips");
    for (const p of PRESETS) {
      const b = el("button", "cc-ed-dot");
      b.style.background = p;
      b.classList.toggle("on", state.settings.accent === p && state.settings.nameColor === p);
      b.addEventListener("click", () => set({ accent: p, nameColor: p }));
      row.appendChild(b);
    }
    return row;
  }

  // quiet: the row already shows the change, only the chat follows (no rebuild)
  function set(change, quiet) {
    state.settings = C.cleanSettings({ ...state.settings, ...change });
    apply();
    if (quiet) return;
    // the rebuilt panel keeps the place it was scrolled to
    const body = document.querySelector("#cc-editor .cc-ed-body");
    const y = body ? body.scrollTop : 0;
    render();
    const again = document.querySelector("#cc-editor .cc-ed-body");
    if (again) again.scrollTop = y;
  }

  function apply() {
    CCChat.applySettings(state.settings);
    CCChat.preview(true, t("sample"));
  }

  function render() {
    const s = state.settings;
    const pos = (state.text && state.text.positions) || {};
    const modes = (state.text && state.text.modes) || {};
    const inputs = (state.text && state.text.inputs) || {};
    const tabNames = Object.assign({ all: "All", ic: "IC", ooc: "OOC" }, state.tabs);
    panel.textContent = "";
    const card = el("div", "cc-ed-card");
    card.appendChild(el("div", "cc-ed-head", t("title", "Chat settings")));
    const body = el("div", "cc-ed-body");
    const themes = (state.text && state.text.themes) || {};
    const resetLook = el("button", "cc-ed-btn ghost cc-ed-small", t("resetColours", "Reset colours"));
    resetLook.addEventListener("click", () => set(Object.fromEntries(LOOK_KEYS.map((k) => [k, state.base[k] ?? ""]))));
    body.append(
      section(t("theme", "Theme"), chips(C.THEMES, (v) => s.theme === v, (v) => set({ theme: v }), (v) => themes[v] || v)),
      section(t("presets", "Presets"), presets()),
      section(t("accent", "Main colour"), colour("accent")),
      section(t("nameColor", "Name tag"), colour("nameColor")),
      section(t("cmdColor", "Command tag"), colour("cmdColor")),
      section(t("textColor", "Text"), colour("textColor", true)),
      resetLook,
    );
    const onOff = (key) => chips([true, false], (v) => s[key] === v, (v) => set({ [key]: v }), (v) => (v ? t("on", "On") : t("off", "Off")));
    body.append(
      section(t("style", "Style"), chips(C.STYLE_NAMES, (v) => s.style === v, (v) => set({ style: v }))),
      section(t("input", "Input bar"), chips(C.INPUT_NAMES, (v) => s.input === v, (v) => set({ input: v }), (v) => inputs[v] || v)),
      section(t("mode", "Messages"), chips(C.MODE_NAMES, (v) => s.mode === v, (v) => set({ mode: v }), (v) => modes[v] || v)),
      section(t("position", "Place"), chips(C.POSITIONS, (v) => s.position === v, (v) => set({ position: v }), (v) => pos[v] || v)),
      section(t("tabs", "Tabs"), onOff("tabs")),
    );
    if (s.tabs) {
      const toggle = (v) => {
        const list = s.tabList.includes(v) ? s.tabList.filter((x) => x !== v) : [...s.tabList, v];
        if (list.length) set({ tabList: list });
      };
      body.append(
        section(t("tabList", "Which tabs"), chips(C.TAB_NAMES, (v) => s.tabList.includes(v), toggle, (v) => tabNames[v])),
        section(t("tabsMouse", "Click tabs with the mouse"), onOff("tabsMouse")),
      );
    }
    body.append(
      section(t("scale", "Size"), slider("scale", 0.05, "")),
      section(t("opacity", "Background"), slider("opacity", 5, "%")),
      section(t("fade", "Fade after (s)"), slider("fade", 1, " s")),
      section(t("rows", "Rows"), slider("rows", 1, "")),
      section(t("width", "Width"), slider("width", 10, " px")),
    );
    card.appendChild(body);

    const buttons = el("div", "cc-ed-buttons");
    const button = (label, cls, fn) => {
      const b = el("button", "cc-ed-btn " + cls, label);
      b.addEventListener("click", fn);
      buttons.appendChild(b);
    };
    button(t("reset", "Reset"), "ghost", () => set(state.base));
    button(t("cancel", "Cancel"), "ghost", close);
    if (state.personal) button(t("saveMine", "Save for me"), "solid", () => save("me"));
    if (state.admin) button(t("saveAll", "Save for everyone"), "solid", () => save("all"));
    card.appendChild(buttons);
    card.appendChild(el("div", "cc-ed-hint", t("hint", "Esc closes without saving")));
    panel.appendChild(card);
  }

  function hide() {
    if (!state) return;
    state = null;
    panel.classList.remove("show");
    panel.textContent = "";
    CCChat.preview(false);
  }

  function close() {
    if (!state) return;
    hide();
    post("editorClose");
  }

  function save(scope) {
    if (!state) return;
    const settings = state.settings;
    hide();
    post("editorSave", { settings, scope });
  }

  document.addEventListener("keydown", (e) => {
    if (state && e.key === "Escape") {
      e.preventDefault();
      close();
    }
  });

  window.CCEditor = {
    handle(m) {
      if (!m.show) return hide();
      const settings = C.cleanSettings(m.settings);
      settings.tabList = settings.tabList || C.TAB_NAMES;
      // the panel follows the screen only, so the Size slider moves just the chat
      const ratio = Math.min(innerWidth / 1920, innerHeight / 1080);
      document.documentElement.style.setProperty("--cc-ed-scale", Math.min(2, Math.max(0.5, 0.9 * Math.pow(ratio, 0.6))).toFixed(3));
      state = { settings, start: settings, base: C.cleanSettings(m.base), admin: !!m.admin, personal: m.personal !== false, text: m.text || {}, tabs: m.tabs || {} };
      panel.classList.add("show");
      apply();
      render();
    },
  };
})();
