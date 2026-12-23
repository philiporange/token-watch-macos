"use strict";

const providerNames = {claude: "Claude", codex: "Codex", gemini: "Gemini", zai: "Z.ai", muse: "Muse", alicloud: "AliCloud", commandcode: "Command Code"};
const rangeOptions = {"24h": "24h", "7d": "7d", "30d": "30d", "90d": "90d", "365d": "1y", all: "All"};
let selectedRange = "7d";
let selectedProvider = "";
let requestNumber = 0;
const content = document.querySelector("#history-content");
const status = document.querySelector("#history-status");
const errorBox = document.querySelector("#history-error");
const reload = document.querySelector("#reload");
const percent = value => `${Number(value).toFixed(1).replace(/\.0$/, "")}%`;
const rate = value => `${Number(value).toFixed(2).replace(/\.?0+$/, "")}%/h`;
const date = value => new Date(value).toLocaleString(undefined, {weekday: "short", day: "numeric", month: "short", hour: "2-digit", minute: "2-digit"});

function element(tag, text, className) {
  const node = document.createElement(tag);
  if (text !== undefined) node.textContent = text;
  if (className) node.className = className;
  return node;
}

function svgElement(tag, attributes, text) {
  const node = document.createElementNS("http://www.w3.org/2000/svg", tag);
  Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, value));
  if (text !== undefined) node.textContent = text;
  return node;
}

function controls() {
  const ranges = document.querySelector("#ranges");
  const providers = document.querySelector("#providers");
  ranges.replaceChildren();
  providers.replaceChildren();
  function chip(parent, key, label, active, select) {
    const button = element("button", label);
    button.type = "button";
    button.setAttribute("aria-pressed", String(active));
    button.addEventListener("click", () => { select(key); controls(); load(); });
    parent.append(button);
  }
  Object.entries(rangeOptions).forEach(([key, label]) => chip(ranges, key, label, selectedRange === key, key => { selectedRange = key; }));
  Object.entries({"": "All providers", ...providerNames}).forEach(([key, label]) => chip(providers, key, label, selectedProvider === key, key => { selectedProvider = key; }));
}

const time = value => new Date(value).getTime();
const HOUR = 3600000;
const DAY = 24 * HOUR;

function plottedPoints(series) {
  const last = series.points.at(-1);
  return !last || time(series.current.t) > time(last.t) ? [...series.points, series.current] : series.points;
}

// Usage only falls when a quota window restarts, and a reading taken after the
// previous one's reset is a new window. Idle windows at zero join up.
function segments(points, kind) {
  const duration = (kind === "5h" ? 5 : kind === "Month" ? 720 : 168) * HOUR;
  const runs = [];
  points.forEach(point => {
    const last = runs.at(-1)?.at(-1);
    if (last) {
      const idle = last.used === 0 && point.used === 0;
      const reset = last.resets_at ? time(last.resets_at) : 0;
      const end = !idle && reset > time(last.t) ? reset : time(last.t) + duration;
      if (last.used - point.used < 1 && time(point.t) < end) {
        runs.at(-1).push(point);
        return;
      }
    }
    runs.push([point]);
  });
  return runs;
}

// Readings inside a flat run do not change the drawn line.
function simplified(run) {
  return run.filter((point, i) => i === 0 || i === run.length - 1
    || run[i - 1].used !== point.used || run[i + 1].used !== point.used);
}

// Every chart shares one time axis. It starts at the first reading in range and
// extends to the latest reset, by at most a quarter of the history shown.
function timeDomain(data) {
  const now = time(data.generated_at);
  const first = Math.min(now, ...data.series.map(s => time(plottedPoints(s)[0].t)));
  const start = Math.min(Math.max(first, data.since ? time(data.since) : first), now - HOUR);
  const span = now - start;
  const ahead = Math.max(0, ...data.series.map(s => s.current.resets_at ? time(s.current.resets_at) - now : 0));
  return {start, now, end: now + Math.min(span * 0.25, ahead + span * 0.02)};
}

// Local-time ticks on whole hours, midnights or first days of the month.
function timeTicks(start, end, count) {
  const days = (end - start) / DAY;
  const fit = (steps, size) => steps.find(step => days / size / step <= count) ?? steps.at(-1);
  const tick = new Date(start);
  let advance, format;
  if (days < 2) {
    const step = fit([1, 2, 3, 6, 12, 24], 1 / 24);
    tick.setHours(Math.floor(tick.getHours() / step) * step, 0, 0, 0);
    advance = () => tick.setHours(tick.getHours() + step);
    format = {hour: "2-digit", minute: "2-digit"};
  } else if (days < 200) {
    const step = fit([1, 2, 7, 14, 28], 1);
    tick.setHours(0, 0, 0, 0);
    advance = () => tick.setDate(tick.getDate() + step);
    format = days < 12 ? {weekday: "short", day: "numeric"} : {day: "numeric", month: "short"};
  } else {
    const step = fit([1, 2, 3, 6, 12, 24, 60], 30);
    tick.setHours(0, 0, 0, 0);
    tick.setMonth(Math.floor(tick.getMonth() / step) * step, 1);
    advance = () => tick.setMonth(tick.getMonth() + step);
    format = {month: "short", year: "numeric"};
  }
  const ticks = [];
  for (; tick.getTime() <= end; advance()) {
    if (tick.getTime() >= start) ticks.push({t: tick.getTime(), label: tick.toLocaleString(undefined, format)});
  }
  return ticks;
}

function projectionRow(series, projection) {
  const lookback = series.kind === "5h" ? "1 h" : series.kind === "Month" ? "3 d" : "24 h";
  const outcome = projection.limit_at
    ? `reaches 100% ${date(projection.limit_at)}`
    : `${percent(projection.at_reset)} at reset ${date(series.current.resets_at)}`;
  const row = element("div", undefined, "projection-row");
  row.append(
    element("span", undefined, `swatch ${projection.method}`),
    element("span", projection.method === "average" ? "Average pace" : `${lookback} trend`, "projection-name"),
    element("span", `${rate(projection.rate_per_hour)} · ${outcome}`, "projection-detail"),
  );
  return row;
}

const plotTop = 8;
const plotBottom = 208;
let chartCount = 0;
let resizeObservers = [];

function chart(series, domain) {
  const {start, now, end} = domain;
  const points = plottedPoints(series);
  const runs = segments(points, series.kind).map(simplified);
  const maximum = points.reduce((max, point) => Math.max(max, point.used), 100) * 1.09;
  const reset = series.current.resets_at ? time(series.current.resets_at) : 0;
  const resetText = reset ? `Reset ${date(reset)}` : "No reset time";
  const gradient = `usage-fill-${++chartCount}`;
  const y = value => plotBottom - value / maximum * (plotBottom - plotTop);
  let right = 0;
  let selected = -1;
  const x = t => (t - start) / (end - start) * right;

  const card = element("article", undefined, "history-chart");
  const heading = element("h3");
  heading.append(element("span", undefined, "series-dot"), `${series.provider_name} · ${series.label}`);
  const titles = element("div");
  titles.append(heading, element("p", resetText, "chart-reset"));
  const header = element("div", undefined, "chart-header");
  header.append(titles, element("strong", percent(series.current.used), "chart-current"));

  const frame = element("div", undefined, "chart-frame");
  frame.tabIndex = 0;
  frame.setAttribute("role", "group");
  frame.setAttribute("aria-label", `${series.provider_name} ${series.label} usage chart, currently ${percent(series.current.used)}. ${resetText}. Use the arrow keys to inspect readings.`);
  const svg = svgElement("svg", {"aria-hidden": "true"});
  const crosshair = svgElement("line", {y1: plotTop, y2: plotBottom, class: "crosshair"});
  const marker = svgElement("circle", {r: 5, class: "point"});
  const inspection = svgElement("g", {visibility: "hidden"});
  inspection.append(crosshair, marker);
  const tooltip = element("div", undefined, "chart-tooltip");
  tooltip.hidden = true;
  frame.append(svg, tooltip);
  const announcement = element("p", undefined, "visually-hidden");
  announcement.setAttribute("aria-live", "polite");
  card.append(header, frame, announcement);

  function draw() {
    const width = frame.clientWidth;
    if (!width) return;
    right = width - 44;
    svg.setAttribute("viewBox", `0 0 ${width} 236`);
    const fill = svgElement("linearGradient", {id: gradient, gradientUnits: "userSpaceOnUse", x1: 0, x2: 0, y1: plotTop, y2: plotBottom});
    fill.append(svgElement("stop", {offset: 0, class: "fill-top"}), svgElement("stop", {offset: 1, class: "fill-bottom"}));
    svg.replaceChildren(fill, svgElement("rect", {x: x(now), y: plotTop, width: right - x(now), height: plotBottom - plotTop, class: "forecast"}));

    [0, 25, 50, 75, 100].forEach(value => {
      svg.append(svgElement("line", {x1: 0, x2: right, y1: y(value), y2: y(value), class: value === 100 ? "limit" : "grid"}));
      if (value % 50 === 0) svg.append(svgElement("text", {x: right + 8, y: y(value) + 4}, `${value}%`));
    });
    timeTicks(start, end, Math.max(2, Math.floor(right / 70))).forEach(({t, label}) => {
      svg.append(svgElement("line", {x1: x(t), x2: x(t), y1: plotBottom, y2: plotBottom + 4, class: "tick"}));
      if (x(t) + 5 + label.length * 7 <= right) svg.append(svgElement("text", {x: x(t) + 5, y: plotBottom + 18}, label));
    });
    if (reset > now && reset <= end) {
      const before = x(reset) > right / 2;
      svg.append(svgElement("line", {x1: x(reset), x2: x(reset), y1: plotTop, y2: plotBottom, class: "reset"}));
      svg.append(svgElement("text", {x: x(reset) + (before ? -6 : 6), y: plotTop + 11, "text-anchor": before ? "end" : "start"}, "Reset"));
    }

    runs.forEach(run => {
      if (run.length === 1) {
        svg.append(svgElement("circle", {cx: x(time(run[0].t)), cy: y(run[0].used), r: 1.5, class: "single"}));
        return;
      }
      const line = run.map((point, i) => `${i ? "L" : "M"}${x(time(point.t)).toFixed(1)},${y(point.used).toFixed(1)}`).join("");
      const area = `${line}V${plotBottom}H${x(time(run[0].t)).toFixed(1)}Z`;
      svg.append(svgElement("path", {d: area, fill: `url(#${gradient})`}));
      svg.append(svgElement("path", {d: line, class: "usage", "stroke-width": runs.length > 60 ? 1.25 : 2}));
    });
    series.projections.forEach(({method, from, to}) => {
      const [t1, t2] = [time(from.t), time(to.t)];
      const shown = t2 > end ? (end - t1) / (t2 - t1) : 1;
      svg.append(svgElement("line", {
        x1: x(t1), y1: y(from.used), x2: x(Math.min(t2, end)), y2: y(from.used + shown * (to.used - from.used)), class: method,
      }));
    });
    svg.append(svgElement("circle", {cx: x(time(series.current.t)), cy: y(series.current.used), r: 5, class: "point"}), inspection);
    if (selected >= 0) inspect(selected);
  }

  function inspect(index) {
    selected = Math.max(0, Math.min(points.length - 1, index));
    const point = points[selected];
    const at = x(time(point.t));
    crosshair.setAttribute("x1", at);
    crosshair.setAttribute("x2", at);
    marker.setAttribute("cx", at);
    marker.setAttribute("cy", y(point.used));
    inspection.setAttribute("visibility", "visible");
    tooltip.replaceChildren(element("strong", percent(point.used)), element("span", date(point.t)));
    tooltip.hidden = false;
    const left = at > right / 2 ? at - tooltip.offsetWidth - 12 : at + 12;
    tooltip.style.left = `${Math.max(0, Math.min(right - tooltip.offsetWidth, left))}px`;
  }

  function dismiss() {
    selected = -1;
    tooltip.hidden = true;
    inspection.setAttribute("visibility", "hidden");
  }

  function inspectAt(event) {
    const t = start + (event.clientX - frame.getBoundingClientRect().left) / right * (end - start);
    let nearest = 0;
    points.forEach((point, i) => {
      if (Math.abs(time(point.t) - t) < Math.abs(time(points[nearest].t) - t)) nearest = i;
    });
    inspect(nearest);
  }

  frame.addEventListener("pointerdown", inspectAt);
  frame.addEventListener("pointermove", inspectAt);
  frame.addEventListener("pointerleave", event => { if (event.pointerType !== "touch") dismiss(); });
  frame.addEventListener("blur", dismiss);
  frame.addEventListener("keydown", event => {
    const last = points.length - 1;
    const target = {
      Home: 0,
      End: last,
      ArrowLeft: selected < 0 ? last : selected - 1,
      ArrowRight: selected < 0 ? last : selected + 1,
    }[event.key];
    if (event.key === "Escape") dismiss();
    if (target === undefined) return;
    event.preventDefault();
    inspect(target);
    announcement.textContent = `${percent(points[selected].used)}, ${date(points[selected].t)}`;
  });

  let pending = 0;
  const observer = new ResizeObserver(() => {
    cancelAnimationFrame(pending);
    pending = requestAnimationFrame(draw);
  });
  observer.observe(frame);
  resizeObservers.push(observer);

  series.projections.forEach(projection => card.append(projectionRow(series, projection)));
  if (!series.projections.length && reset) card.append(element("p", "Not enough history yet", "projection-detail"));
  return card;
}

function summaryTable(series) {
  const wrapper = element("div", undefined, "history-table-wrap");
  wrapper.tabIndex = 0;
  wrapper.setAttribute("aria-label", "Provider summary; scroll horizontally for all columns");
  const table = element("table", undefined, "history-table");
  table.append(element("caption", "Pace summary"));
  const header = element("tr");
  ["Series", "Current %", "Average %/h", "Trend %/h", "At reset", "Reaches 100 %"].forEach(label => {
    const th = element("th", label); th.scope = "col"; header.append(th);
  });
  const head = element("thead"); head.append(header); table.append(head);
  const body = element("tbody");
  series.forEach(s => {
    const average = s.projections.find(p => p.method === "average");
    const trend = s.projections.find(p => p.method === "trend");
    const reset = s.projections.map(p => `${p.method === "average" ? "Avg" : "Trend"}: ${percent(p.at_reset)}`).join(" · ") || "—";
    const limit = s.projections.map(p => `${p.method === "average" ? "Avg" : "Trend"}: ${p.limit_at ? date(p.limit_at) : "—"}`).join(" · ") || "—";
    const row = element("tr");
    [s.label, percent(s.current.used), average ? rate(average.rate_per_hour) : "—", trend ? rate(trend.rate_per_hour) : "—", reset, limit].forEach(value => row.append(element("td", value)));
    body.append(row);
  });
  table.append(body); wrapper.append(table); return wrapper;
}

function render(data) {
  resizeObservers.forEach(observer => observer.disconnect());
  resizeObservers = [];
  content.replaceChildren();
  const domain = timeDomain(data);
  if (!data.series.length) {
    content.append(element("p", "No history in this range. Fresh successful readings appear as providers are refreshed.", "history-status"));
  }
  Object.entries(providerNames).forEach(([key, name]) => {
    const series = data.series.filter(s => s.provider === key);
    if (!series.length) return;
    const section = element("section", undefined, "history-provider");
    section.style.setProperty("--accent", `var(--${key})`);
    section.append(element("h2", name));
    series.forEach(s => section.append(chart(s, domain)));
    section.append(summaryTable(series));
    content.append(section);
  });
  status.textContent = `Updated ${date(data.generated_at)} · Stored hourly or when usage changes by at least 1 percentage point.`;
}

async function load() {
  const request = ++requestNumber;
  reload.disabled = true;
  status.textContent = "Loading history…";
  try {
    const params = new URLSearchParams({range: selectedRange});
    if (selectedProvider) params.set("provider", selectedProvider);
    const response = await fetch(`/history?${params}`);
    if (!response.ok) throw new Error(`Server returned ${response.status}`);
    const data = await response.json();
    if (request !== requestNumber) return;
    render(data);
    errorBox.classList.remove("is-visible");
  } catch (error) {
    if (request !== requestNumber) return;
    errorBox.textContent = `Could not load history: ${error.message}. Use Reload to try again.`;
    errorBox.classList.add("is-visible");
    status.textContent = content.childElementCount ? "Showing the last loaded history." : "History unavailable.";
  } finally {
    if (request === requestNumber) reload.disabled = false;
  }
}

reload.addEventListener("click", load);
controls();
load();
setInterval(load, 5 * 60 * 1000);
