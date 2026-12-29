//+------------------------------------------------------------------+
//|                               GDL_Spread_ATR_Session_HUD_Free.mq5|
//|                    Copyright 2026, GDL Trader (MIT License)      |
//|              https://gdltrader.com/en/tools/trading-cost-calculator/ |
//+------------------------------------------------------------------+
#property copyright   "GDL Trader"
#property link        "https://gdltrader.com/en/tools/trading-cost-calculator/"
#property version     "1.00"
#property description "Free lightweight HUD showing live spread (points/pips & % of ATR), daily range vs ADR, and active UTC session."
#property indicator_chart_window
#property indicator_plots 0

//--- Input parameters
input int                InpAtrPeriod       = 14;                  // ATR Period
input int                InpAdrDays         = 14;                  // ADR Lookback (Completed Days)
input ENUM_BASE_CORNER   InpCorner          = CORNER_RIGHT_UPPER;  // Panel Corner
input int                InpOffsetX         = 14;                  // Horizontal Margin (px)
input int                InpOffsetY         = 24;                  // Vertical Margin (px)
input double             InpHighSpreadAtrPct = 15.0;               // Amber/Red Threshold (% of ATR)

//--- Constants
#define GDL_PREFIX "GDL_FREE_HUD_"

//--- Globals
int g_atrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Helper: create or update a rectangle background                  |
//+------------------------------------------------------------------+
void SetRect(const string name, const int x, const int y, const int w, const int h, const color bg, const color border)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
}

//+------------------------------------------------------------------+
//| Helper: create or update a text label                            |
//+------------------------------------------------------------------+
void SetLabel(const string name, const int x, const int y, const string text, const color clr, const int fontSize = 9, const bool bold = false)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
//| Helper: active UTC trading session label                         |
//+------------------------------------------------------------------+
string GetUtcSessionName(color &sessionColor)
{
   MqlDateTime dt;
   TimeToStruct(TimeGMT(), dt);
   int h = dt.hour;
   if(h >= 14 && h < 16) { sessionColor = C'88,214,173'; return "London + NY Overlap"; }
   if(h >= 8  && h < 14) { sessionColor = C'235,208,116'; return "London"; }
   if(h >= 16 && h < 21) { sessionColor = C'56,189,248';  return "New York"; }
   if(h >= 0  && h < 8)  { sessionColor = C'148,163,184'; return "Asia"; }
   sessionColor = C'245,158,11';
   return "Rollover / Quiet";
}

//+------------------------------------------------------------------+
//| Helper: calculate ADR from completed daily bars                  |
//+------------------------------------------------------------------+
double CalcAdrPoints(const int days)
{
   int avail = iBars(_Symbol, PERIOD_D1);
   if(avail < 3) return 0.0;
   int count = MathMin(days, avail - 2);
   if(count <= 0) return 0.0;
   double sum = 0.0;
   int used = 0;
   for(int i = 1; i <= count; i++)
   {
      double hi = iHigh(_Symbol, PERIOD_D1, i);
      double lo = iLow(_Symbol, PERIOD_D1, i);
      if(hi > lo && _Point > 0.0)
      {
         sum += (hi - lo) / _Point;
         used++;
      }
   }
   return used > 0 ? sum / used : 0.0;
}

//+------------------------------------------------------------------+
//| Render panel                                                     |
//+------------------------------------------------------------------+
void UpdateHud()
{
   const int panelW = 246;
   const int panelH = 128;
   const bool rightCorner = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   const int rectX = rightCorner ? (InpOffsetX + panelW) : InpOffsetX;
   const int textX = rightCorner ? (InpOffsetX + panelW - 12) : (InpOffsetX + 12);
   const int yBase = InpOffsetY;

   color bg     = C'10,20,32';
   color border = C'229,193,88';
   color gold   = C'235,208,116';
   color white  = C'226,232,240';
   color muted  = C'148,163,184';
   color green  = C'88,214,173';
   color amber  = C'245,158,11';
   color red    = C'248,113,113';

   long spreadPts = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double pipDiv  = (_Digits == 3 || _Digits == 5) ? 10.0 : 1.0;
   double spreadPips = spreadPts / pipDiv;

   double atrBuf[];
   double atrVal = 0.0;
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 1, 1, atrBuf) == 1)
      atrVal = atrBuf[0];

   double atrPts = (_Point > 0.0) ? (atrVal / _Point) : 0.0;
   double spreadAtrPct = (atrPts > 0.0) ? (spreadPts / atrPts) * 100.0 : 0.0;
   color  spreadClr = (spreadAtrPct >= InpHighSpreadAtrPct * 1.5) ? red : ((spreadAtrPct >= InpHighSpreadAtrPct) ? amber : green);

   double todayHi = iHigh(_Symbol, PERIOD_D1, 0);
   double todayLo = iLow(_Symbol, PERIOD_D1, 0);
   double dayPts  = (_Point > 0.0 && todayHi >= todayLo) ? (todayHi - todayLo) / _Point : 0.0;
   double adrPts  = CalcAdrPoints(InpAdrDays);
   double adrUsed = (adrPts > 0.0) ? (dayPts / adrPts) * 100.0 : 0.0;
   color  adrClr  = (adrUsed >= 100.0) ? amber : white;

   color sessClr = muted;
   string sessTxt = GetUtcSessionName(sessClr);

   SetRect(GDL_PREFIX + "BG", rectX, yBase, panelW, panelH, bg, border);
   SetLabel(GDL_PREFIX + "TITLE", textX, yBase + 9,  "GDL Spread & ATR HUD  |  " + _Symbol, gold, 9, true);
   SetLabel(GDL_PREFIX + "L_SPR", textX, yBase + 31, StringFormat("Spread: %I64d pts (%.1f pips)", spreadPts, spreadPips), white, 9, false);
   SetLabel(GDL_PREFIX + "L_SAT", textX, yBase + 50, StringFormat("Spread / ATR(%d): %.1f%%", InpAtrPeriod, spreadAtrPct), spreadClr, 9, true);
   SetLabel(GDL_PREFIX + "L_ATR", textX, yBase + 69, StringFormat("ATR(%d): %.1f pips  |  ADR(%d): %.0f pts", InpAtrPeriod, atrPts / pipDiv, InpAdrDays, adrPts), muted, 8, false);
   SetLabel(GDL_PREFIX + "L_ADR", textX, yBase + 87, StringFormat("Today Range: %.0f pts (%.0f%% ADR)", dayPts, adrUsed), adrClr, 9, false);
   SetLabel(GDL_PREFIX + "L_SES", textX, yBase + 106, "Session (UTC): " + sessTxt, sessClr, 8, true);

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   g_atrHandle = iATR(_Symbol, PERIOD_CURRENT, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
   {
      Print("GDL_Spread_ATR_Session_HUD_Free: Failed to create iATR handle.");
      return(INIT_FAILED);
   }
   EventSetTimer(1);
   UpdateHud();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ObjectsDeleteAll(0, GDL_PREFIX);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Timer update (keeps UTC session & spread live on quiet ticks)    |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateHud();
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < InpAtrPeriod + 2)
      return(0);
   UpdateHud();
   return(rates_total);
}
//+------------------------------------------------------------------+
