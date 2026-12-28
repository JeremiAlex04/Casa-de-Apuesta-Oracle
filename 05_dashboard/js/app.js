(() => {
  const DATA = window.BETTING_DATA;
  const Charts = window.Charts;

  const STATUS_COLOR = {
    GANADA: "#10b981",
    ACTIVA: "#f59e0b",
    PERDIDA: "#f43f5e"
  };

  const VIEWS = {
    resumen: {
      title: "Resumen Operativo",
      subtitle: "Actividad real de apuestas, usuarios activos y flujo financiero."
    },
    apuestas: {
      title: "Apuestas y Riesgo",
      subtitle: "Mercados preferidos, exposición por liga y relación monto-cuota."
    },
    usuarios: {
      title: "Usuarios y Saldos",
      subtitle: "Activación de cuentas, captación mensual, saldos y ranking de apostadores."
    },
    finanzas: {
      title: "Flujo Financiero",
      subtitle: "Entradas, salidas y detalle de transacciones registradas."
    }
  };

  const state = {
    view: "resumen",
    filters: {
      estado: "",
      liga: "",
      modalidad: "",
      usuario: ""
    },
    toggles: {
      resumenEstado: "count",
      resumenMes: "amount",
      modalidad: "all",
      saldo: "all",
      ranking: "10",
      txType: "ALL"
    }
  };

  const ligaMap = new Map(DATA.ligas.map((l) => [l.id, l]));
  const equipoMap = new Map(DATA.equipos.map((e) => [e.id, e]));
  const partidoMap = new Map(DATA.partidos.map((p) => [p.id, p]));
  const modalidadMap = new Map(DATA.modalidades.map((m) => [m.id, m]));
  const usuarioMap = new Map(DATA.usuarios.map((u) => [u.id, u]));

  const enrichedBets = DATA.apuestas.map((a) => {
    const partido = partidoMap.get(a.idPartido);
    const liga = partido ? ligaMap.get(partido.idLiga) : null;
    const local = partido ? equipoMap.get(partido.idLocal) : null;
    const visitante = partido ? equipoMap.get(partido.idVisitante) : null;
    const modalidad = modalidadMap.get(a.idModalidad);
    const usuario = usuarioMap.get(a.idUsuario);
    return {
      ...a,
      mes: a.fecha.slice(0, 7),
      idLiga: liga ? liga.id : null,
      ligaNombre: liga ? liga.nombre : "Sin liga",
      partidoLabel: local && visitante ? `${local.nombre} vs ${visitante.nombre}` : `Partido #${a.idPartido}`,
      modalidadNombre: modalidad ? modalidad.tipo : "Sin modalidad",
      usuarioNombre: usuario ? usuario.nombre : `Usuario #${a.idUsuario}`
    };
  });

  const activeUserIds = new Set(enrichedBets.map((b) => b.idUsuario));

  const enrichedTxs = DATA.transacciones.map((t) => {
    const usuario = usuarioMap.get(t.idUsuario);
    return {
      ...t,
      mes: t.fecha.slice(0, 7),
      usuarioNombre: usuario ? usuario.nombre : `Usuario #${t.idUsuario}`
    };
  });

  const fmtMoney = (n) => {
    const num = Number(n);
    const abs = Math.abs(num).toLocaleString("es-PE", {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
    return `${num < 0 ? "-" : ""}S/ ${abs}`;
  };

  const fmtMoneyShort = (n) => {
    const num = Number(n);
    const abs = Math.abs(num).toLocaleString("es-PE", {
      maximumFractionDigits: 0
    });
    return `${num < 0 ? "-" : ""}S/ ${abs}`;
  };

  const fmtInt = (n) => Number(n).toLocaleString("es-PE");

  const shortMonth = (ym) => {
    const [y, m] = ym.split("-");
    const names = ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"];
    return `${names[Number(m) - 1]} ${y.slice(2)}`;
  };

  function populateFilterOptions() {
    const ligaSelect = document.getElementById("filterLiga");
    const ligasUsadas = [...new Set(enrichedBets.map((b) => b.idLiga))]
      .map((id) => ligaMap.get(id))
      .filter(Boolean)
      .sort((a, b) => a.nombre.localeCompare(b.nombre, "es"));
    ligasUsadas.forEach((l) => ligaSelect.add(new Option(l.nombre, String(l.id))));

    const modSelect = document.getElementById("filterModalidad");
    const modsUsadas = [...new Set(enrichedBets.map((b) => b.idModalidad))]
      .map((id) => modalidadMap.get(id))
      .filter(Boolean)
      .sort((a, b) => a.tipo.localeCompare(b.tipo, "es"));
    modsUsadas.forEach((m) => modSelect.add(new Option(m.tipo, String(m.id))));

    const userSelect = document.getElementById("filterUsuario");
    [...activeUserIds]
      .map((id) => usuarioMap.get(id))
      .filter(Boolean)
      .sort((a, b) => a.nombre.localeCompare(b.nombre, "es"))
      .forEach((u) => userSelect.add(new Option(u.nombre, String(u.id))));
  }

  function getFilteredBets() {
    return enrichedBets.filter((b) => {
      if (state.filters.estado && b.estado !== state.filters.estado) return false;
      if (state.filters.liga && String(b.idLiga) !== state.filters.liga) return false;
      if (state.filters.modalidad && String(b.idModalidad) !== state.filters.modalidad) return false;
      if (state.filters.usuario && String(b.idUsuario) !== state.filters.usuario) return false;
      return true;
    });
  }

  function getFilteredTxs() {
    return enrichedTxs.filter((t) => {
      if (state.filters.usuario && String(t.idUsuario) !== state.filters.usuario) return false;
      return true;
    });
  }

  function toggleFilter(key, value) {
    state.filters[key] = state.filters[key] === String(value) ? "" : String(value);
    syncFilterInputs();
    render();
  }

  function syncFilterInputs() {
    document.getElementById("filterEstado").value = state.filters.estado;
    document.getElementById("filterLiga").value = state.filters.liga;
    document.getElementById("filterModalidad").value = state.filters.modalidad;
    document.getElementById("filterUsuario").value = state.filters.usuario;
  }

  function renderChips() {
    const container = document.getElementById("activeChips");
    container.replaceChildren();

    const entries = Object.entries(state.filters).filter(([, v]) => v !== "");
    if (!entries.length) {
      const info = document.createElement("span");
      info.className = "chip-info";
      info.textContent = "Mostrando todos los registros reales · Selecciona un gráfico o filtro lateral para segmentar";
      container.appendChild(info);
      return;
    }

    const labels = {
      estado: (v) => `Estado: ${v}`,
      liga: (v) => `Liga: ${ligaMap.get(Number(v))?.nombre || v}`,
      modalidad: (v) => `Modalidad: ${modalidadMap.get(Number(v))?.tipo || v}`,
      usuario: (v) => `Usuario: ${usuarioMap.get(Number(v))?.nombre || v}`
    };

    entries.forEach(([k, v]) => {
      const chip = document.createElement("button");
      chip.type = "button";
      chip.className = "chip";
      chip.textContent = `${labels[k](v)} ×`;
      chip.addEventListener("click", () => {
        state.filters[k] = "";
        syncFilterInputs();
        render();
      });
      container.appendChild(chip);
    });
  }

  function renderKPIs(bets, txs) {
    const kpiGrid = document.getElementById("kpiGrid");
    kpiGrid.replaceChildren();

    const totalApostado = bets.reduce((s, b) => s + b.monto, 0);
    const activas = bets.filter((b) => b.estado === "ACTIVA");
    const exposicion = activas.reduce((s, b) => s + b.gananciaPotencial, 0);
    const usuariosEnFiltro = new Set(bets.map((b) => b.idUsuario)).size;
    const depositos = txs.filter((t) => t.tipo === "DEPOSITO").reduce((s, t) => s + t.monto, 0);
    const retiros = Math.abs(txs.filter((t) => t.tipo === "RETIRO").reduce((s, t) => s + t.monto, 0));

    const cards = [
      {
        label: "Total apostado",
        value: fmtMoney(totalApostado),
        meta: `${fmtInt(bets.length)} apuestas · Ticket prom. ${bets.length ? fmtMoney(totalApostado / bets.length) : "S/ 0.00"}`,
        color: "#38bdf8"
      },
      {
        label: "Exposición activa",
        value: fmtMoney(exposicion),
        meta: `${fmtInt(activas.length)} boletos abiertos · Riesgo en juego`,
        color: "#f59e0b"
      },
      {
        label: "Usuarios activos",
        value: `${usuariosEnFiltro} / ${DATA.usuarios.length}`,
        meta: `${((activeUserIds.size / DATA.usuarios.length) * 100).toFixed(0)}% tasa de activación global`,
        color: "#10b981"
      },
      {
        label: "Flujo neto (Dep. - Ret.)",
        value: fmtMoney(depositos - retiros),
        meta: `Depósitos ${fmtMoneyShort(depositos)} · Retiros ${fmtMoneyShort(retiros)}`,
        color: depositos >= retiros ? "#10b981" : "#f43f5e"
      }
    ];

    cards.forEach((c) => {
      const card = document.createElement("div");
      card.className = "kpi-card";
      card.innerHTML = `
        <div class="kpi-top">
          <span>${c.label}</span>
          <span class="kpi-dot" style="background:${c.color}"></span>
        </div>
        <strong class="kpi-value">${c.value}</strong>
        <span class="kpi-meta">${c.meta}</span>
      `;
      kpiGrid.appendChild(card);
    });
  }

  function groupBy(list, keyFn) {
    const map = new Map();
    list.forEach((item) => {
      const k = keyFn(item);
      if (!map.has(k)) map.set(k, []);
      map.get(k).push(item);
    });
    return map;
  }

  function buildFlowItems(txs) {
    const order = ["DEPOSITO", "GANANCIA", "BONO", "COMISION", "APUESTA", "RETIRO"];
    const labels = {
      DEPOSITO: "Depósitos",
      GANANCIA: "Ganancias",
      BONO: "Bonos",
      COMISION: "Comisiones",
      APUESTA: "Apuestas",
      RETIRO: "Retiros"
    };
    const grouped = groupBy(txs, (t) => t.tipo);
    return order
      .filter((k) => grouped.has(k))
      .map((k) => {
        const list = grouped.get(k);
        return {
          key: k,
          label: labels[k] || k,
          value: list.reduce((s, t) => s + t.monto, 0),
          count: list.length
        };
      });
  }

  function renderResumen(bets, txs) {
    const modeEstado = state.toggles.resumenEstado;
    const estadoGroups = ["GANADA", "ACTIVA", "PERDIDA"].map((st) => {
      const list = bets.filter((b) => b.estado === st);
      const monto = list.reduce((s, b) => s + b.monto, 0);
      return {
        key: st,
        label: st.charAt(0) + st.slice(1).toLowerCase(),
        value: modeEstado === "count" ? list.length : monto,
        color: STATUS_COLOR[st],
        extra: modeEstado === "count" ? `Monto: ${fmtMoney(monto)}` : `Boletos: ${list.length}`
      };
    });

    const totalEstado = estadoGroups.reduce((s, g) => s + g.value, 0);
    Charts.renderDonut(document.getElementById("chartResumenEstado"), estadoGroups, {
      centerValue: modeEstado === "count" ? fmtInt(totalEstado) : fmtMoneyShort(totalEstado),
      centerLabel: modeEstado === "count" ? "apuestas" : "apostado",
      formatValue: modeEstado === "count" ? fmtInt : fmtMoney,
      onSelect: (key) => toggleFilter("estado", key)
    });

    Charts.renderDivergingBars(document.getElementById("chartResumenFlujo"), buildFlowItems(txs), {
      formatValue: fmtMoney
    });

    const modeMes = state.toggles.resumenMes;
    const byMes = [...groupBy(bets, (b) => b.mes).entries()]
      .sort((a, b) => a[0].localeCompare(b[0]))
      .map(([mes, list]) => {
        const monto = list.reduce((s, b) => s + b.monto, 0);
        return {
          label: shortMonth(mes),
          fullLabel: mes,
          value: modeMes === "amount" ? monto : list.length,
          shortValue: modeMes === "amount" ? fmtMoneyShort(monto) : String(list.length),
          tooltipLines: [`Boletos: ${list.length}`, `Monto: ${fmtMoney(monto)}`]
        };
      });

    Charts.renderVerticalBars(document.getElementById("chartResumenMeses"), byMes, {
      formatValue: modeMes === "amount" ? fmtMoney : fmtInt
    });

    const byLiga = [...groupBy(bets, (b) => b.idLiga).entries()]
      .map(([id, list]) => {
        const monto = list.reduce((s, b) => s + b.monto, 0);
        const nombre = ligaMap.get(id)?.nombre || "Sin liga";
        return {
          key: String(id),
          label: nombre,
          value: monto,
          tooltipLines: [`Monto: ${fmtMoney(monto)}`, `Boletos: ${list.length}`]
        };
      })
      .sort((a, b) => b.value - a.value);

    Charts.renderHorizontalBars(document.getElementById("chartResumenLigas"), byLiga, {
      formatValue: fmtMoney,
      onSelect: (key) => toggleFilter("liga", key)
    });
  }

  function renderApuestas(bets) {
    const modeMod = state.toggles.modalidad;
    const filteredForMod = modeMod === "alt" ? bets.filter((b) => b.modalidadNombre !== "Resultado Final") : bets;

    const byMod = [...groupBy(filteredForMod, (b) => b.idModalidad).entries()]
      .map(([id, list]) => {
        const monto = list.reduce((s, b) => s + b.monto, 0);
        const nombre = modalidadMap.get(id)?.tipo || "Sin modalidad";
        return {
          key: String(id),
          label: nombre,
          value: list.length,
          tooltipLines: [`Boletos: ${list.length}`, `Monto: ${fmtMoney(monto)}`]
        };
      })
      .sort((a, b) => b.value - a.value);

    document.getElementById("modalidadHint").textContent = `${byMod.length} mercados visibles`;
    Charts.renderHorizontalBars(document.getElementById("chartModalidades"), byMod, {
      formatValue: (v) => `${v} ap.`,
      onSelect: (key) => toggleFilter("modalidad", key)
    });

    const scatterPoints = bets.map((b) => ({
      x: b.cuota,
      y: b.monto,
      color: STATUS_COLOR[b.estado] || "#38bdf8",
      title: `${b.usuarioNombre} · ${b.estado}`,
      lines: [
        `${b.partidoLabel} (${b.ligaNombre})`,
        `Predicción: ${b.prediccion}`,
        `Monto: ${fmtMoney(b.monto)} · Cuota: ${b.cuota.toFixed(2)}x`,
        `Retorno potencial: ${fmtMoney(b.gananciaPotencial)}`
      ]
    }));
    Charts.renderScatter(document.getElementById("chartScatter"), scatterPoints);

    const byLiga = [...groupBy(bets, (b) => b.idLiga).entries()]
      .map(([id, list]) => {
        const monto = list.reduce((s, b) => s + b.monto, 0);
        const nombre = ligaMap.get(id)?.nombre || "Sin liga";
        return {
          key: String(id),
          label: nombre,
          value: list.length,
          tooltipLines: [`Boletos: ${list.length}`, `Monto total: ${fmtMoney(monto)}`]
        };
      })
      .sort((a, b) => b.value - a.value);

    Charts.renderHorizontalBars(document.getElementById("chartApuestasLigas"), byLiga, {
      formatValue: (v) => `${v} ap.`,
      onSelect: (key) => toggleFilter("liga", key)
    });

    const ranges = [
      { label: "1.0–1.99x", test: (c) => c < 2 },
      { label: "2.0–2.49x", test: (c) => c >= 2 && c < 2.5 },
      { label: "2.5–2.99x", test: (c) => c >= 2.5 && c < 3 },
      { label: "3.0–3.99x", test: (c) => c >= 3 && c < 4 },
      { label: "4.0x+", test: (c) => c >= 4 }
    ];
    const cuotaItems = ranges.map((r) => {
      const list = bets.filter((b) => r.test(b.cuota));
      const monto = list.reduce((s, b) => s + b.monto, 0);
      return {
        label: r.label,
        value: list.length,
        shortValue: String(list.length),
        tooltipLines: [`Boletos: ${list.length}`, `Monto: ${fmtMoney(monto)}`]
      };
    });
    Charts.renderVerticalBars(document.getElementById("chartCuotas"), cuotaItems, {
      formatValue: (v) => `${v} apuestas`,
      color: "#f59e0b",
      peakColor: "#10b981"
    });
  }

  function renderUsuarios(bets) {
    const actContainer = document.getElementById("chartActivacion");
    const totalU = DATA.usuarios.length;
    const activosCount = activeUserIds.size;
    const inactivosCount = totalU - activosCount;
    const pctActivos = ((activosCount / totalU) * 100).toFixed(1);
    const pctInactivos = ((inactivosCount / totalU) * 100).toFixed(1);

    actContainer.innerHTML = `
      <div class="activation-wrap">
        <div class="stacked-bar" role="img" aria-label="${activosCount} activos y ${inactivosCount} sin apuestas">
          <div class="stacked-seg" style="width:${pctActivos}%;background:#10b981"></div>
          <div class="stacked-seg" style="width:${pctInactivos}%;background:#334155"></div>
        </div>
        <div class="activation-stats">
          <div class="mini-box">
            <span>Con apuestas y transacciones</span>
            <strong style="color:#10b981">${activosCount} (${pctActivos}%)</strong>
          </div>
          <div class="mini-box">
            <span>Registrados sin actividad</span>
            <strong>${inactivosCount} (${pctInactivos}%)</strong>
          </div>
        </div>
        <div class="note-box">
          En los datos reales de Oracle, 20 usuarios concentran las 131 apuestas y las 148 transacciones registradas; los otros 180 mantienen cuenta y saldo inicial sin movimientos.
        </div>
      </div>
    `;

    const modeSaldo = state.toggles.saldo;
    const usersPool = DATA.usuarios.filter((u) => {
      if (modeSaldo === "active") return activeUserIds.has(u.id);
      if (modeSaldo === "inactive") return !activeUserIds.has(u.id);
      return true;
    });

    const saldoBins = [
      { label: "< S/ 1.5k", test: (s) => s < 1500 },
      { label: "S/ 1.5k–2.5k", test: (s) => s >= 1500 && s < 2500 },
      { label: "S/ 2.5k–3.5k", test: (s) => s >= 2500 && s < 3500 },
      { label: "S/ 3.5k–4.5k", test: (s) => s >= 3500 && s < 4500 },
      { label: "S/ 4.5k+", test: (s) => s >= 4500 }
    ];
    const saldoItems = saldoBins.map((b) => {
      const list = usersPool.filter((u) => b.test(u.saldo));
      return {
        label: b.label,
        value: list.length,
        shortValue: String(list.length),
        tooltipLines: [`Usuarios: ${list.length}`, `Participación: ${usersPool.length ? ((list.length / usersPool.length) * 100).toFixed(1) : 0}%`]
      };
    });
    Charts.renderVerticalBars(document.getElementById("chartSaldos"), saldoItems, {
      formatValue: (v) => `${v} usuarios`
    });

    const regByMonth = [...groupBy(DATA.usuarios, (u) => u.fechaRegistro.slice(0, 7)).entries()]
      .sort((a, b) => a[0].localeCompare(b[0]))
      .map(([mes, list]) => ({
        label: shortMonth(mes),
        fullLabel: mes,
        value: list.length,
        shortValue: String(list.length),
        tooltipLines: [`Registros nuevos: ${list.length}`]
      }));
    Charts.renderVerticalBars(document.getElementById("chartRegistros"), regByMonth, {
      formatValue: (v) => `${v} usuarios`,
      height: 210
    });

    const limit = Number(state.toggles.ranking);
    const byUser = [...groupBy(bets, (b) => b.idUsuario).entries()]
      .map(([id, list]) => {
        const user = usuarioMap.get(id);
        const ganadas = list.filter((b) => b.estado === "GANADA").length;
        const resueltas = list.filter((b) => b.estado === "GANADA" || b.estado === "PERDIDA").length;
        const apostado = list.reduce((s, b) => s + b.monto, 0);
        return {
          id,
          nombre: user ? user.nombre : `Usuario #${id}`,
          apuestas: list.length,
          ganadas,
          efectividad: resueltas ? (ganadas / resueltas) * 100 : 0,
          apostado,
          saldo: user ? user.saldo : 0
        };
      })
      .sort((a, b) => b.apostado - a.apostado)
      .slice(0, limit);

    const tbody = document.getElementById("rankingBody");
    tbody.replaceChildren();
    if (!byUser.length) {
      const tr = document.createElement("tr");
      tr.innerHTML = `<td colspan="7" style="text-align:center;padding:24px;color:var(--muted)">Sin usuarios para los filtros activos.</td>`;
      tbody.appendChild(tr);
      return;
    }

    byUser.forEach((u) => {
      const tr = document.createElement("tr");
      tr.innerHTML = `
        <td><strong>${u.nombre}</strong></td>
        <td class="num">${u.apuestas}</td>
        <td class="num">${u.ganadas}</td>
        <td class="num">${u.efectividad.toFixed(0)}%</td>
        <td class="num">${fmtMoney(u.apostado)}</td>
        <td class="num">${fmtMoney(u.saldo)}</td>
        <td class="num"><button type="button" class="btn-table">Ver detalle</button></td>
      `;
      tr.querySelector(".btn-table").addEventListener("click", () => openUserModal(u.id));
      tbody.appendChild(tr);
    });
  }

  function renderFinanzas(txs) {
    Charts.renderDivergingBars(document.getElementById("chartFinanzasTipos"), buildFlowItems(txs), {
      formatValue: fmtMoney
    });

    const txByMonth = [...groupBy(txs, (t) => t.mes).entries()]
      .sort((a, b) => a[0].localeCompare(b[0]))
      .map(([mes, list]) => {
        const neto = list.reduce((s, t) => s + t.monto, 0);
        return {
          label: shortMonth(mes),
          fullLabel: mes,
          value: list.length,
          shortValue: String(list.length),
          tooltipLines: [`Movimientos: ${list.length}`, `Flujo neto: ${neto >= 0 ? "+" : ""}${fmtMoney(neto)}`]
        };
      });
    Charts.renderVerticalBars(document.getElementById("chartFinanzasMeses"), txByMonth, {
      formatValue: (v) => `${v} movs`
    });

    const typeFilter = state.toggles.txType;
    const visibleTxs = txs
      .filter((t) => typeFilter === "ALL" || t.tipo === typeFilter)
      .slice()
      .sort((a, b) => b.fecha.localeCompare(a.fecha));

    document.getElementById("txCountLabel").textContent = `${visibleTxs.length} movimientos mostrados`;
    const tbody = document.getElementById("txBody");
    tbody.replaceChildren();

    if (!visibleTxs.length) {
      const tr = document.createElement("tr");
      tr.innerHTML = `<td colspan="5" style="text-align:center;padding:24px;color:var(--muted)">Sin transacciones para esta selección.</td>`;
      tbody.appendChild(tr);
      return;
    }

    visibleTxs.slice(0, 60).forEach((t) => {
      const tr = document.createElement("tr");
      const badgeCls = `badge-${t.tipo.toLowerCase()}`;
      const amountCls = t.monto >= 0 ? "pos" : "neg";
      tr.innerHTML = `
        <td>${t.fecha}</td>
        <td>${t.usuarioNombre}</td>
        <td><span class="badge ${badgeCls}">${t.tipo}</span></td>
        <td>${t.descripcion}</td>
        <td class="num div-val ${amountCls}">${t.monto >= 0 ? "+" : ""}${fmtMoney(t.monto)}</td>
      `;
      tbody.appendChild(tr);
    });
  }

  function openUserModal(userId) {
    const user = usuarioMap.get(userId);
    if (!user) return;
    const bets = enrichedBets.filter((b) => b.idUsuario === userId).sort((a, b) => b.fecha.localeCompare(a.fecha));
    const ganadas = bets.filter((b) => b.estado === "GANADA").length;
    const apostado = bets.reduce((s, b) => s + b.monto, 0);

    document.getElementById("modalUserName").textContent = user.nombre;
    document.getElementById("modalUserMeta").textContent = `${user.correo} · Registro: ${user.fechaRegistro} · ID ${user.id}`;

    const kpis = document.getElementById("modalKpis");
    kpis.innerHTML = `
      <div class="modal-kpi"><span>Saldo actual</span><strong>${fmtMoney(user.saldo)}</strong></div>
      <div class="modal-kpi"><span>Apuestas</span><strong>${bets.length}</strong></div>
      <div class="modal-kpi"><span>Ganadas</span><strong style="color:#10b981">${ganadas}</strong></div>
      <div class="modal-kpi"><span>Total apostado</span><strong>${fmtMoney(apostado)}</strong></div>
    `;

    const body = document.getElementById("modalBetsBody");
    body.replaceChildren();
    bets.forEach((b) => {
      const tr = document.createElement("tr");
      tr.innerHTML = `
        <td>${b.fecha}</td>
        <td><strong>${b.partidoLabel}</strong><br><small style="color:var(--muted)">${b.ligaNombre} · ${b.modalidadNombre}</small></td>
        <td>${b.prediccion}</td>
        <td class="num">${b.cuota.toFixed(2)}x</td>
        <td class="num">${fmtMoney(b.monto)}</td>
        <td><span class="badge badge-${b.estado.toLowerCase()}">${b.estado}</span></td>
      `;
      body.appendChild(tr);
    });

    document.getElementById("userModal").hidden = false;
  }

  function closeUserModal() {
    document.getElementById("userModal").hidden = true;
  }

  function setView(viewKey) {
    const valid = Object.hasOwn(VIEWS, viewKey) ? viewKey : "resumen";
    state.view = valid;
    document.getElementById("viewTitle").textContent = VIEWS[valid].title;
    document.getElementById("viewSubtitle").textContent = VIEWS[valid].subtitle;

    document.querySelectorAll(".nav-link").forEach((a) => {
      const active = a.dataset.view === valid;
      a.classList.toggle("active", active);
      if (active) a.setAttribute("aria-current", "page");
      else a.removeAttribute("aria-current");
    });

    document.querySelectorAll(".view-section").forEach((sec) => {
      sec.hidden = sec.dataset.section !== valid;
    });

    document.getElementById("sidebar").classList.remove("open");
    document.getElementById("menuToggle").setAttribute("aria-expanded", "false");
    render();
  }

  function bindSegmented(containerId, toggleKey) {
    const wrap = document.getElementById(containerId);
    wrap.querySelectorAll("button").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.toggles[toggleKey] = btn.dataset.mode;
        wrap.querySelectorAll("button").forEach((b) => b.setAttribute("aria-pressed", String(b === btn)));
        render();
      });
    });
  }

  function render() {
    const bets = getFilteredBets();
    const txs = getFilteredTxs();
    renderChips();
    renderKPIs(bets, txs);

    if (state.view === "resumen") renderResumen(bets, txs);
    if (state.view === "apuestas") renderApuestas(bets);
    if (state.view === "usuarios") renderUsuarios(bets);
    if (state.view === "finanzas") renderFinanzas(txs);
  }

  function init() {
    populateFilterOptions();

    document.getElementById("filterEstado").addEventListener("change", (e) => {
      state.filters.estado = e.target.value;
      render();
    });
    document.getElementById("filterLiga").addEventListener("change", (e) => {
      state.filters.liga = e.target.value;
      render();
    });
    document.getElementById("filterModalidad").addEventListener("change", (e) => {
      state.filters.modalidad = e.target.value;
      render();
    });
    document.getElementById("filterUsuario").addEventListener("change", (e) => {
      state.filters.usuario = e.target.value;
      render();
    });

    document.getElementById("clearFilters").addEventListener("click", () => {
      state.filters = { estado: "", liga: "", modalidad: "", usuario: "" };
      syncFilterInputs();
      render();
    });

    document.getElementById("printBtn").addEventListener("click", () => window.print());

    document.getElementById("menuToggle").addEventListener("click", () => {
      const open = document.getElementById("sidebar").classList.toggle("open");
      document.getElementById("menuToggle").setAttribute("aria-expanded", String(open));
    });

    document.getElementById("closeModal").addEventListener("click", closeUserModal);
    document.getElementById("userModal").addEventListener("click", (e) => {
      if (e.target.id === "userModal") closeUserModal();
    });
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") closeUserModal();
    });

    bindSegmented("resumenEstadoToggle", "resumenEstado");
    bindSegmented("resumenMesToggle", "resumenMes");
    bindSegmented("modalidadToggle", "modalidad");
    bindSegmented("saldoToggle", "saldo");
    bindSegmented("rankingToggle", "ranking");
    bindSegmented("txTypeFilter", "txType");

    window.addEventListener("hashchange", () => setView(location.hash.slice(1)));
    setView(location.hash.slice(1) || "resumen");
  }

  init();
})();
