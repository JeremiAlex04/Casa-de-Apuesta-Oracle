(() => {
  const SVG_NS = "http://www.w3.org/2000/svg";
  const tooltip = document.getElementById("tooltip");

  function showTooltip(event, title, lines) {
    if (!tooltip) return;
    tooltip.replaceChildren();
    const strong = document.createElement("strong");
    strong.textContent = title;
    tooltip.appendChild(strong);
    lines.forEach((line) => {
      const span = document.createElement("span");
      span.textContent = line;
      tooltip.appendChild(span);
    });
    tooltip.hidden = false;
    moveTooltip(event);
  }

  function moveTooltip(event) {
    if (!tooltip || tooltip.hidden) return;
    const pad = 14;
    const x = Math.min(window.innerWidth - tooltip.offsetWidth - pad, event.clientX + pad);
    const y = Math.min(window.innerHeight - tooltip.offsetHeight - pad, event.clientY + pad);
    tooltip.style.left = `${Math.max(pad, x)}px`;
    tooltip.style.top = `${Math.max(pad, y)}px`;
  }

  function hideTooltip() {
    if (!tooltip) return;
    tooltip.hidden = true;
  }

  function svgEl(tag, attrs = {}) {
    const el = document.createElementNS(SVG_NS, tag);
    Object.entries(attrs).forEach(([k, v]) => el.setAttribute(k, String(v)));
    return el;
  }

  function renderEmpty(container, message = "Sin datos para los filtros seleccionados.") {
    container.replaceChildren();
    const box = document.createElement("div");
    box.className = "chart-empty";
    box.textContent = message;
    container.appendChild(box);
  }

  function renderDonut(container, items, { centerValue, centerLabel, formatValue, onSelect }) {
    container.replaceChildren();
    const total = items.reduce((acc, d) => acc + d.value, 0);
    if (!total) {
      renderEmpty(container);
      return;
    }

    const wrap = document.createElement("div");
    wrap.className = "donut-wrap";

    const svg = svgEl("svg", { class: "donut-svg", viewBox: "0 0 180 180", role: "img", "aria-label": centerLabel });
    const r = 64;
    const c = 2 * Math.PI * r;
    let offset = 0;

    items.forEach((item) => {
      if (item.value <= 0) return;
      const frac = item.value / total;
      const dash = frac * c;
      const circle = svgEl("circle", {
        cx: 90,
        cy: 90,
        r,
        fill: "none",
        stroke: item.color,
        "stroke-width": 22,
        "stroke-dasharray": `${dash} ${c - dash}`,
        "stroke-dashoffset": -offset,
        transform: "rotate(-90 90 90)",
        class: "svg-bar"
      });
      offset += dash;
      circle.addEventListener("mouseenter", (e) =>
        showTooltip(e, item.label, [
          `${formatValue(item.value)} (${(frac * 100).toFixed(1)}%)`,
          ...(item.extra ? [item.extra] : [])
        ])
      );
      circle.addEventListener("mousemove", moveTooltip);
      circle.addEventListener("mouseleave", hideTooltip);
      if (onSelect) {
        circle.addEventListener("click", () => onSelect(item.key));
      }
      svg.appendChild(circle);
    });

    const valText = svgEl("text", {
      x: 90,
      y: 86,
      "text-anchor": "middle",
      fill: "#f1f5f9",
      "font-size": "20",
      "font-weight": "700"
    });
    valText.textContent = centerValue;
    svg.appendChild(valText);

    const lblText = svgEl("text", {
      x: 90,
      y: 105,
      "text-anchor": "middle",
      fill: "#8ea1b5",
      "font-size": "11"
    });
    lblText.textContent = centerLabel;
    svg.appendChild(lblText);

    const legend = document.createElement("div");
    legend.className = "donut-legend";

    items.forEach((item) => {
      const pct = total ? ((item.value / total) * 100).toFixed(1) : "0.0";
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "legend-item";
      if (onSelect) {
        btn.addEventListener("click", () => onSelect(item.key));
      }

      const swatch = document.createElement("span");
      swatch.className = "legend-swatch";
      swatch.style.background = item.color;

      const label = document.createElement("span");
      label.className = "legend-label";
      label.textContent = item.label;

      const val = document.createElement("span");
      val.className = "legend-val";
      val.textContent = formatValue(item.value);

      const p = document.createElement("span");
      p.className = "legend-pct";
      p.textContent = `${pct}%`;

      btn.append(swatch, label, val, p);
      legend.appendChild(btn);
    });

    wrap.append(svg, legend);
    container.appendChild(wrap);
  }

  function renderHorizontalBars(container, items, { formatValue, color = "#38bdf8", onSelect }) {
    container.replaceChildren();
    if (!items.length) {
      renderEmpty(container);
      return;
    }

    const max = Math.max(...items.map((d) => d.value), 1);
    const list = document.createElement("div");
    list.className = "hbar-list";

    items.forEach((item, idx) => {
      const row = document.createElement(onSelect ? "button" : "div");
      if (onSelect) row.type = "button";
      row.className = onSelect ? "hbar-row" : "hbar-row static";

      const name = document.createElement("span");
      name.className = "hbar-name";
      name.textContent = item.label;
      name.title = item.label;

      const track = document.createElement("span");
      track.className = "hbar-track";
      const fill = document.createElement("span");
      fill.className = "hbar-fill";
      fill.style.width = `${Math.max(2, (item.value / max) * 100)}%`;
      fill.style.background = item.color || (idx === 0 ? "#10b981" : color);
      track.appendChild(fill);

      const val = document.createElement("span");
      val.className = "hbar-val";
      val.textContent = formatValue(item.value);

      row.append(name, track, val);

      if (item.tooltipLines) {
        row.addEventListener("mouseenter", (e) => showTooltip(e, item.label, item.tooltipLines));
        row.addEventListener("mousemove", moveTooltip);
        row.addEventListener("mouseleave", hideTooltip);
      }
      if (onSelect) {
        row.addEventListener("click", () => onSelect(item.key));
      }
      list.appendChild(row);
    });

    container.appendChild(list);
  }

  function renderVerticalBars(container, items, { formatValue, color = "#38bdf8", peakColor = "#10b981", height = 220 }) {
    container.replaceChildren();
    if (!items.length) {
      renderEmpty(container);
      return;
    }

    const width = Math.max(460, items.length * 42);
    const pad = { top: 24, right: 12, bottom: 36, left: 12 };
    const plotW = width - pad.left - pad.right;
    const plotH = height - pad.top - pad.bottom;
    const max = Math.max(...items.map((d) => d.value), 1);

    const svg = svgEl("svg", { class: "svg-chart", viewBox: `0 0 ${width} ${height}` });

    for (let i = 0; i <= 3; i += 1) {
      const y = pad.top + (plotH * i) / 3;
      svg.appendChild(svgEl("line", { x1: pad.left, y1: y, x2: width - pad.right, y2: y, class: "svg-grid" }));
    }

    const step = plotW / items.length;
    const barW = Math.min(34, step * 0.62);

    items.forEach((item, i) => {
      const h = (item.value / max) * plotH;
      const x = pad.left + i * step + (step - barW) / 2;
      const y = pad.top + plotH - h;
      const isPeak = item.value === max && item.value > 0;

      const rect = svgEl("rect", {
        x,
        y,
        width: barW,
        height: Math.max(2, h),
        rx: 4,
        fill: item.color || (isPeak ? peakColor : color),
        class: "svg-bar"
      });

      rect.addEventListener("mouseenter", (e) =>
        showTooltip(e, item.fullLabel || item.label, item.tooltipLines || [formatValue(item.value)])
      );
      rect.addEventListener("mousemove", moveTooltip);
      rect.addEventListener("mouseleave", hideTooltip);
      svg.appendChild(rect);

      if (items.length <= 12 || isPeak || i % 2 === 0) {
        const vText = svgEl("text", {
          x: x + barW / 2,
          y: y - 6,
          "text-anchor": "middle",
          class: "svg-val-text"
        });
        vText.textContent = item.shortValue || formatValue(item.value);
        svg.appendChild(vText);
      }

      const xText = svgEl("text", {
        x: x + barW / 2,
        y: height - 12,
        "text-anchor": "middle",
        class: "svg-axis-text"
      });
      xText.textContent = item.label;
      svg.appendChild(xText);
    });

    container.appendChild(svg);
  }

  function renderDivergingBars(container, items, { formatValue }) {
    container.replaceChildren();
    if (!items.length) {
      renderEmpty(container);
      return;
    }

    const maxAbs = Math.max(...items.map((d) => Math.abs(d.value)), 1);
    const list = document.createElement("div");
    list.className = "div-list";

    items.forEach((item) => {
      const row = document.createElement("div");
      row.className = "div-row";

      const label = document.createElement("span");
      label.className = "div-label";
      label.textContent = item.label;

      const track = document.createElement("div");
      track.className = "div-track";

      const left = document.createElement("div");
      left.className = "div-left";
      const axis = document.createElement("div");
      axis.className = "div-axis";
      const right = document.createElement("div");
      right.className = "div-right";

      const pct = Math.max(3, (Math.abs(item.value) / maxAbs) * 100);
      const bar = document.createElement("div");
      bar.className = "div-bar";
      bar.style.width = `${pct}%`;

      if (item.value >= 0) {
        bar.style.background = "#10b981";
        right.appendChild(bar);
      } else {
        bar.style.background = "#f43f5e";
        left.appendChild(bar);
      }

      track.append(left, axis, right);

      const val = document.createElement("span");
      val.className = `div-val ${item.value >= 0 ? "pos" : "neg"}`;
      val.textContent = `${item.value >= 0 ? "+" : ""}${formatValue(item.value)}`;

      row.append(label, track, val);
      row.addEventListener("mouseenter", (e) =>
        showTooltip(e, item.label, [
          `Total: ${item.value >= 0 ? "+" : ""}${formatValue(item.value)}`,
          `Movimientos: ${item.count}`
        ])
      );
      row.addEventListener("mousemove", moveTooltip);
      row.addEventListener("mouseleave", hideTooltip);
      list.appendChild(row);
    });

    container.appendChild(list);
  }

  function renderScatter(container, points) {
    container.replaceChildren();
    if (!points.length) {
      renderEmpty(container);
      return;
    }

    const width = 520;
    const height = 240;
    const pad = { top: 18, right: 20, bottom: 34, left: 52 };
    const plotW = width - pad.left - pad.right;
    const plotH = height - pad.top - pad.bottom;

    const maxX = Math.max(...points.map((p) => p.x), 4);
    const maxY = Math.max(...points.map((p) => p.y), 50);

    const svg = svgEl("svg", { class: "svg-chart", viewBox: `0 0 ${width} ${height}` });

    for (let i = 0; i <= 4; i += 1) {
      const y = pad.top + (plotH * i) / 4;
      svg.appendChild(svgEl("line", { x1: pad.left, y1: y, x2: width - pad.right, y2: y, class: "svg-grid" }));
      const val = Math.round(maxY * (1 - i / 4));
      const t = svgEl("text", { x: pad.left - 8, y: y + 4, "text-anchor": "end", class: "svg-axis-text" });
      t.textContent = `S/ ${val}`;
      svg.appendChild(t);
    }

    for (let i = 0; i <= 4; i += 1) {
      const x = pad.left + (plotW * i) / 4;
      const val = (maxX * (i / 4)).toFixed(1);
      const t = svgEl("text", { x, y: height - 10, "text-anchor": "middle", class: "svg-axis-text" });
      t.textContent = `${val}x`;
      svg.appendChild(t);
    }

    points.forEach((pt) => {
      const cx = pad.left + (pt.x / maxX) * plotW;
      const cy = pad.top + plotH - (pt.y / maxY) * plotH;
      const dot = svgEl("circle", {
        cx,
        cy,
        r: 4.5,
        fill: pt.color,
        "fill-opacity": 0.78,
        stroke: "#0b1116",
        "stroke-width": 1,
        class: "svg-dot"
      });
      dot.addEventListener("mouseenter", (e) => {
        dot.setAttribute("r", "7");
        showTooltip(e, pt.title, pt.lines);
      });
      dot.addEventListener("mousemove", moveTooltip);
      dot.addEventListener("mouseleave", () => {
        dot.setAttribute("r", "4.5");
        hideTooltip();
      });
      svg.appendChild(dot);
    });

    const legend = document.createElement("div");
    legend.className = "scatter-legend";
    [
      ["Ganada", "#10b981"],
      ["Activa", "#f59e0b"],
      ["Perdida", "#f43f5e"]
    ].forEach(([lbl, col]) => {
      const span = document.createElement("span");
      const dot = document.createElement("i");
      dot.style.background = col;
      span.append(dot, document.createTextNode(lbl));
      legend.appendChild(span);
    });

    container.append(svg, legend);
  }

  window.Charts = {
    renderDonut,
    renderHorizontalBars,
    renderVerticalBars,
    renderDivergingBars,
    renderScatter,
    renderEmpty
  };
})();
