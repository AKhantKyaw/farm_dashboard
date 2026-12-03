class User {
  final String id;
  final String name;
  final String email;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'].toString(),
    name: j['name'],
    email: j['email'],
    role: j['role'] ?? 'admin',
  );
}

class Field {
  final int id;
  final String name;
  final double sizeHectares;
  final String? location;
  final String? soilType;
  final int? plantingCount;
  final String landType;

  Field({
    required this.id,
    required this.name,
    required this.sizeHectares,
    this.location,
    this.soilType,
    this.plantingCount,
    this.landType = 'owned',
  });

  factory Field.fromJson(Map<String, dynamic> j) => Field(
    id: j['id'],
    name: j['name'],
    sizeHectares: double.tryParse('${j['size_hectares']}') ?? 0,
    location: j['location'],
    soilType: j['soil_type'],
    plantingCount: j['planting_count'],
    landType: j['land_type'] ?? 'owned',
  );
}

class Planting {
  final int id;
  final int fieldId;
  final String fieldName;
  final String cropVariety;
  final String plantingDate;
  final String? expectedHarvestDate;
  final String? harvestDate;
  final String status;
  final double? yieldKg;
  final String? notes;

  Planting({
    required this.id,
    required this.fieldId,
    required this.fieldName,
    required this.cropVariety,
    required this.plantingDate,
    this.expectedHarvestDate,
    this.harvestDate,
    required this.status,
    this.yieldKg,
    this.notes,
  });

  factory Planting.fromJson(Map<String, dynamic> j) => Planting(
    id: j['id'],
    fieldId: j['field_id'],
    fieldName: j['field_name'] ?? '',
    cropVariety: j['crop_variety'],
    plantingDate: j['planting_date'],
    expectedHarvestDate: j['expected_harvest_date'],
    harvestDate: j['harvest_date'],
    status: j['status'],
    yieldKg: double.tryParse('${j['yield_kg']}'),
    notes: j['notes'],
  );
}

class Expense {
  final int id;
  final String category;
  final double amount;
  final String expenseDate;
  final String? description;
  final String? fieldName;
  final int? fieldId;

  Expense({
    required this.id,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.description,
    this.fieldName,
    this.fieldId,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
    id: j['id'],
    category: j['category'],
    amount: double.tryParse('${j['amount']}') ?? 0,
    expenseDate: j['expense_date'],
    description: j['description'],
    fieldName: j['field_name'],
    fieldId: int.tryParse('${j['field_id']}'),
  );
}

class Sale {
  final int id;
  final String? buyer;
  final double quantityKg;
  final double pricePerKg;
  final double total;
  final String saleDate;
  final String? cropVariety;
  final String? fieldName;

  Sale({
    required this.id,
    this.buyer,
    required this.quantityKg,
    required this.pricePerKg,
    required this.total,
    required this.saleDate,
    this.cropVariety,
    this.fieldName,
  });

  factory Sale.fromJson(Map<String, dynamic> j) => Sale(
    id: j['id'],
    buyer: j['buyer'],
    quantityKg: double.tryParse('${j['quantity_kg']}') ?? 0,
    pricePerKg: double.tryParse('${j['price_per_kg']}') ?? 0,
    total: double.tryParse('${j['total']}') ?? 0,
    saleDate: j['sale_date'],
    cropVariety: j['crop_variety'],
    fieldName: j['field_name'],
  );
}

class SensorReading {
  final int id;
  final int fieldId;
  final String fieldName;
  final double? temperature;
  final double? humidity;
  final double? soilMoisture;
  final double? rainfall;
  final String recordedAt;

  SensorReading({
    required this.id,
    required this.fieldId,
    required this.fieldName,
    this.temperature,
    this.humidity,
    this.soilMoisture,
    this.rainfall,
    required this.recordedAt,
  });

  factory SensorReading.fromJson(Map<String, dynamic> j) => SensorReading(
    id: j['id'],
    fieldId: j['field_id'],
    fieldName: j['field_name'] ?? '',
    temperature: double.tryParse('${j['temperature']}'),
    humidity: double.tryParse('${j['humidity']}'),
    soilMoisture: double.tryParse('${j['soil_moisture']}'),
    rainfall: double.tryParse('${j['rainfall']}'),
    recordedAt: j['recorded_at'] ?? '',
  );
}

class DashboardSummary {
  final double totalExpense;
  final double totalSales;
  final double profit;
  final int fieldCount;
  final int growingCount;
  final SensorReading? latestReading;
  final List<Map<String, dynamic>> expenseByCategory;
  final List<Map<String, dynamic>> expenseByMonth;
  final List<Map<String, dynamic>> salesByMonth;

  DashboardSummary({
    required this.totalExpense,
    required this.totalSales,
    required this.profit,
    required this.fieldCount,
    required this.growingCount,
    this.latestReading,
    required this.expenseByCategory,
    required this.expenseByMonth,
    required this.salesByMonth,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> j) => DashboardSummary(
    totalExpense: double.tryParse('${j['total_expense']}') ?? 0,
    totalSales: double.tryParse('${j['total_sales']}') ?? 0,
    profit: double.tryParse('${j['profit']}') ?? 0,
    fieldCount: j['field_count'] ?? 0,
    growingCount: j['growing_count'] ?? 0,
    latestReading: j['latest_reading'] == null
        ? null
        : SensorReading.fromJson(j['latest_reading']),
    expenseByCategory: (j['expense_by_category'] as List? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList(),
    expenseByMonth: (j['expense_by_month'] as List? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList(),
    salesByMonth: (j['sales_by_month'] as List? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList(),
  );
}
