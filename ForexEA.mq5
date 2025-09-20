//+------------------------------------------------------------------+
//|                                          SimpleMA_EA.mq5         |
//+------------------------------------------------------------------+
#property copyright "Iaren Terfa Cornelius"
#property version   "1.00"
#property strict

input int FastMA = 10;
input int SlowMA = 30;
input double Lots = 0.1;
input double StopLoss = 100; // points
input double TakeProfit = 200; // points
input ENUM_TIMEFRAMES Timeframe = PERIOD_M15;

double FastPrev, FastCurr, SlowPrev, SlowCurr;

int OnInit() {
  return(INIT_SUCCEEDED);
}

void OnTick() {
  // Calculate MAs
  FastCurr = iMA(NULL, Timeframe, FastMA, 0, MODE_SMA, PRICE_CLOSE, 0);
  FastPrev = iMA(NULL, Timeframe, FastMA, 0, MODE_SMA, PRICE_CLOSE, 1);
  SlowCurr = iMA(NULL, Timeframe, SlowMA, 0, MODE_SMA, PRICE_CLOSE, 0);
  SlowPrev = iMA(NULL, Timeframe, SlowMA, 0, MODE_SMA, PRICE_CLOSE, 1);

  // Check existing positions
  int total = PositionsTotal();
  bool hasBuy = false, hasSell = false;
  for(int i=0;i<total;i++){
    ulong ticket = PositionGetTicket(i);
    if(PositionSelectByTicket(ticket)) {
      string sym = PositionGetString(POSITION_SYMBOL);
      if(sym == Symbol()) {
        int type = PositionGetInteger(POSITION_TYPE);
        if(type == POSITION_TYPE_BUY) hasBuy = true;
        if(type == POSITION_TYPE_SELL) hasSell = true;
      }
    }
  }

  // Crossover logic
  if(FastPrev <= SlowPrev && FastCurr > SlowCurr && !hasBuy) {
    // Buy
    tradeBuy();
  }
  if(FastPrev >= SlowPrev && FastCurr < SlowCurr && !hasSell) {
    // Sell
    tradeSell();
  }
}

void tradeBuy(){
  MqlTradeRequest req; MqlTradeResult res; MqlTradeCheckResult check;
  ZeroMemory(req); ZeroMemory(res);
  req.action = TRADE_ACTION_DEAL;
  req.symbol = Symbol();
  req.volume = Lots;
  req.type = ORDER_TYPE_BUY;
  req.price = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
  req.sl = NormalizeDouble(req.price - StopLoss * _Point, _Digits);
  req.tp = NormalizeDouble(req.price + TakeProfit * _Point, _Digits);
  req.deviation = 10;
  req.magic = 123456;
  OrderSend(req, res);
}

void tradeSell(){
  MqlTradeRequest req; MqlTradeResult res; MqlTradeCheckResult check;
  ZeroMemory(req); ZeroMemory(res);
  req.action = TRADE_ACTION_DEAL;
  req.symbol = Symbol();
  req.volume = Lots;
  req.type = ORDER_TYPE_SELL;
  req.price = SymbolInfoDouble(Symbol(), SYMBOL_BID);
  req.sl = NormalizeDouble(req.price + StopLoss * _Point, _Digits);
  req.tp = NormalizeDouble(req.price - TakeProfit * _Point, _Digits);
  req.deviation = 10;
  req.magic = 123456;
  OrderSend(req, res);
}
