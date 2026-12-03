class Stock {
  final String symbol;
  final String name;
  final int startPaise;
  const Stock(this.symbol, this.name, this.startPaise);
}

const kStocks = <Stock>[
  Stock('RELIANCE', 'Reliance Industries', 295000),
  Stock('TCS', 'Tata Consultancy Services', 410000),
  Stock('INFY', 'Infosys', 185000),
  Stock('HDFCBANK', 'HDFC Bank', 172000),
  Stock('ICICIBANK', 'ICICI Bank', 125000),
  Stock('SBIN', 'State Bank of India', 82000),
  Stock('ITC', 'ITC Ltd', 46000),
  Stock('LT', 'Larsen & Toubro', 365000),
  Stock('BHARTIARTL', 'Bharti Airtel', 168000),
  Stock('AXISBANK', 'Axis Bank', 118000),
];

Stock stockOf(String symbol) => kStocks.firstWhere((s) => s.symbol == symbol);
