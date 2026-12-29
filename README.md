# GDL Trader · Free Open-Source Trading Utilities (MIT)

Two lightweight, free, open-source risk and execution-cost utilities for **TradingView (Pine Script v6)** and **MetaTrader 5 (MQL5)**.

Built for transparent risk sizing and market-context checks — no account required, no locked code, no hidden fees.

---

## Included Tools

### 1. TradingView · `GDL_Position_Size_RR_Table_Free.pine`
- **Language:** Pine Script `//@version=6` (`overlay=true`, non-repainting)
- **What it displays:**
  - Exact monetary risk (`Account Capital × Risk %`)
  - Estimated units / contracts (`Risk Amount / (SL Distance × Point Value)`)
  - Stop Loss mode: **ATR Multiple** or **Manual Price** (with safe ATR fallback)
  - SL distance in price, `%`, `ticks`, and `ATR` multiple
  - Reference `1:1`, custom `Target R:R`, and `1:3` levels
  - Optional dashed Entry / SL / TP reference lines on the latest bar
- **Web companion (free calculator):** https://gdltrader.com/en/tools/position-size/  
- **Browser workstation (free alternative):** https://gdltrader.com/en/free-tradingview-alternative/

### 2. MetaTrader 5 · `GDL_Spread_ATR_Session_HUD_Free.mq5`
- **Language:** Pure MQL5 (compiles cleanly with 0 errors in MetaEditor 5)
- **What it displays:**
  - Live spread in **points** and **pips**
  - **Spread as % of ATR(14)** with color alert (green / amber / red) so you immediately see when trading friction eats too much of current volatility
  - Current daily range vs **ADR(14)** completed days (`% ADR used`)
  - Active **UTC trading session** (`Asia`, `London`, `London + NY Overlap`, `New York`, `Rollover / Quiet`)
  - Automatic cleanup on removal (`OnDeinit`)
- **Web companion (free cost calculator):** https://gdltrader.com/en/tools/trading-cost-calculator/  
- **Spanish position-size calculator:** https://gdltrader.com/es/herramientas/tamano-posicion/

---

## Quick Installation

### TradingView
1. Open any chart on TradingView → **Pine Editor**.
2. Paste the contents of [`tradingview/GDL_Position_Size_RR_Table_Free.pine`](tradingview/GDL_Position_Size_RR_Table_Free.pine).
3. Click **Add to chart** and adjust your capital, risk %, and R:R in Settings.

### MetaTrader 5
1. Open MT5 → `File` → `Open Data Folder` → `MQL5/Indicators/`.
2. Copy [`mql5/GDL_Spread_ATR_Session_HUD_Free.mq5`](mql5/GDL_Spread_ATR_Session_HUD_Free.mq5) there.
3. Open **MetaEditor** (`F4`), open the file, and press `F7` to compile.
4. Drag the indicator from MT5 Navigator onto any chart.

---

## Resumen en Español

Este repositorio reúne 2 utilidades educativas gratuitas (licencia MIT) de código abierto:
1. **TradingView (Pine v6):** tabla discreta de riesgo monetario, unidades teóricas, distancia al Stop Loss (en precio, %, ticks y múltiplo de ATR) y objetivos `1:1 / R:R / 1:3`.
2. **MetaTrader 5 (MQL5):** panel compacto con spread en vivo (`pts`, `pips` y `% del ATR`), rango diario frente a `ADR(14)` y sesión UTC activa.

Calculadoras web gratuitas relacionadas:
- [Calculadora de Tamaño de Posición (ES)](https://gdltrader.com/es/herramientas/tamano-posicion/)
- [Position Size Calculator (EN)](https://gdltrader.com/en/tools/position-size/)
- [Trading Cost Calculator (EN)](https://gdltrader.com/en/tools/trading-cost-calculator/)
- [Free TradingView Alternative](https://gdltrader.com/en/free-tradingview-alternative/)

---

## Disclaimer & License

Released under the **MIT License**. Educational and analytical utilities only — not financial advice. Always verify contract specifications, spread, commissions, and slippage with your broker before placing live orders.
