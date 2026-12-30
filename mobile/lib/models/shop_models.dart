double parseShopNum(dynamic value) => double.tryParse('$value') ?? 0;

DateTime parseShopDate(dynamic value) =>
    DateTime.tryParse('$value') ?? DateTime.now();

class ShopOutlet {
  final String id;
  final String name;
  final String address;
  final String phone;

  const ShopOutlet({
    required this.id,
    required this.name,
    this.address = '',
    this.phone = '',
  });

  factory ShopOutlet.fromJson(Map<String, dynamic> json) => ShopOutlet(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
      );
}

class ShopProduct {
  final String id;
  final String name;
  final String sku;
  final double buyPrice;
  final double sellPrice;
  final String unit;
  final double minStock;
  final double stock;

  const ShopProduct({
    required this.id,
    required this.name,
    this.sku = '',
    this.buyPrice = 0,
    this.sellPrice = 0,
    this.unit = 'piece',
    this.minStock = 0,
    this.stock = 0,
  });

  bool get isLow => minStock > 0 && stock <= minStock;

  factory ShopProduct.fromJson(Map<String, dynamic> json) => ShopProduct(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        sku: json['sku']?.toString() ?? '',
        buyPrice: parseShopNum(json['buy_price']),
        sellPrice: parseShopNum(json['sell_price']),
        unit: json['unit']?.toString() ?? 'piece',
        minStock: parseShopNum(json['min_stock']),
        stock: parseShopNum(json['stock']),
      );
}

class ShopSaleLine {
  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double amount;

  const ShopSaleLine({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  factory ShopSaleLine.fromJson(Map<String, dynamic> json) => ShopSaleLine(
        productId: json['product']?.toString() ?? '',
        productName: json['product_name']?.toString() ?? '',
        quantity: parseShopNum(json['quantity']),
        unitPrice: parseShopNum(json['unit_price']),
        amount: parseShopNum(json['amount']),
      );
}

class ShopSale {
  final String id;
  final String number;
  final double total;
  final String note;
  final DateTime createdAt;
  final List<ShopSaleLine> lines;

  const ShopSale({
    required this.id,
    required this.number,
    required this.total,
    this.note = '',
    required this.createdAt,
    this.lines = const [],
  });

  factory ShopSale.fromJson(Map<String, dynamic> json) {
    final raw = json['lines'];
    final lines = <ShopSaleLine>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          lines.add(ShopSaleLine.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return ShopSale(
      id: json['id']?.toString() ?? '',
      number: json['number']?.toString() ?? '',
      total: parseShopNum(json['total']),
      note: json['note']?.toString() ?? '',
      createdAt: parseShopDate(json['created_at']),
      lines: lines,
    );
  }
}

class ShopCashEntry {
  final String id;
  final String kind;
  final String category;
  final double amount;
  final String note;
  final DateTime happenedAt;

  const ShopCashEntry({
    required this.id,
    required this.kind,
    required this.category,
    required this.amount,
    this.note = '',
    required this.happenedAt,
  });

  bool get isIn => kind == 'in';

  factory ShopCashEntry.fromJson(Map<String, dynamic> json) => ShopCashEntry(
        id: json['id']?.toString() ?? '',
        kind: json['kind']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        amount: parseShopNum(json['amount']),
        note: json['note']?.toString() ?? '',
        happenedAt: parseShopDate(json['happened_at']),
      );
}

class ShopReport {
  final String from;
  final String to;
  final String? shopName;
  final double revenue;
  final double cogs;
  final double margin;
  final double purchases;
  final double expenses;
  final double cashIn;
  final double cashOut;
  final double cashBalance;
  final double stockValue;
  final int salesCount;
  final List<ShopProduct> lowStock;
  final List<ShopSale> recentSales;

  const ShopReport({
    this.from = '',
    this.to = '',
    this.shopName,
    this.revenue = 0,
    this.cogs = 0,
    this.margin = 0,
    this.purchases = 0,
    this.expenses = 0,
    this.cashIn = 0,
    this.cashOut = 0,
    this.cashBalance = 0,
    this.stockValue = 0,
    this.salesCount = 0,
    this.lowStock = const [],
    this.recentSales = const [],
  });

  factory ShopReport.fromJson(Map<String, dynamic> json) {
    final low = <ShopProduct>[];
    final rawLow = json['low_stock'];
    if (rawLow is List) {
      for (final item in rawLow) {
        if (item is Map) {
          final m = Map<String, dynamic>.from(item);
          low.add(ShopProduct(
            id: m['id']?.toString() ?? '',
            name: m['name']?.toString() ?? '',
            stock: parseShopNum(m['stock']),
            minStock: parseShopNum(m['min_stock']),
          ));
        }
      }
    }
    final sales = <ShopSale>[];
    final rawSales = json['recent_sales'];
    if (rawSales is List) {
      for (final item in rawSales) {
        if (item is Map) {
          sales.add(ShopSale.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return ShopReport(
      from: json['from']?.toString() ?? '',
      to: json['to']?.toString() ?? '',
      shopName: json['shop_name']?.toString(),
      revenue: parseShopNum(json['revenue']),
      cogs: parseShopNum(json['cogs']),
      margin: parseShopNum(json['margin']),
      purchases: parseShopNum(json['purchases']),
      expenses: parseShopNum(json['expenses']),
      cashIn: parseShopNum(json['cash_in']),
      cashOut: parseShopNum(json['cash_out']),
      cashBalance: parseShopNum(json['cash_balance']),
      stockValue: parseShopNum(json['stock_value']),
      salesCount: int.tryParse('${json['sales_count'] ?? 0}') ?? 0,
      lowStock: low,
      recentSales: sales,
    );
  }
}
