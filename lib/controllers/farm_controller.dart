import '../models/models.dart';
import '../services/api_service.dart';

/// Coordinates farm data operations between the views and API service.
class FarmController {
  Future<List<Field>> getFields() => Api.getFields();
  Future<void> addField(Map<String, dynamic> data) => Api.addField(data);
  Future<void> updateField(int id, Map<String, dynamic> data) =>
      Api.updateField(id, data);
  Future<void> deleteField(int id) => Api.deleteField(id);

  Future<List<Planting>> getPlantings() => Api.getPlantings();
  Future<void> addPlanting(Map<String, dynamic> data) => Api.addPlanting(data);
  Future<void> updatePlanting(int id, Map<String, dynamic> data) =>
      Api.updatePlanting(id, data);
  Future<void> deletePlanting(int id) => Api.deletePlanting(id);

  Future<List<Expense>> getExpenses() => Api.getExpenses();
  Future<void> addExpense(Map<String, dynamic> data) => Api.addExpense(data);
  Future<void> addExpenses(List<Map<String, dynamic>> items) =>
      Api.addExpenses(items);
  Future<void> updateExpense(int id, Map<String, dynamic> data) =>
      Api.updateExpense(id, data);
  Future<void> deleteExpense(int id) => Api.deleteExpense(id);

  Future<List<Sale>> getSales() => Api.getSales();
  Future<void> addSale(Map<String, dynamic> data) => Api.addSale(data);
  Future<void> deleteSale(int id) => Api.deleteSale(id);

  Future<List<SensorReading>> getReadings() => Api.getReadings();
  Future<void> addReading(Map<String, dynamic> data) => Api.addReading(data);

  Future<DashboardSummary> getDashboard() => Api.getDashboard();
}
