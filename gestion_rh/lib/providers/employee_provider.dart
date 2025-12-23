import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/employee_service.dart';

class EmployeeProvider with ChangeNotifier {
  final EmployeeService _employeeService = EmployeeService();
  
  List<Employee> _employees = [];
  List<String> _departments = [];
  List<String> _positions = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedDepartment;
  String? _selectedPosition;

  // Getters
  List<Employee> get employees => _employees;
  List<String> get departments => _departments;
  List<String> get positions => _positions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedDepartment => _selectedDepartment;
  String? get selectedPosition => _selectedPosition;

  // Setters
  set selectedDepartment(String? department) {
    _selectedDepartment = department;
    notifyListeners();
    fetchFilteredEmployees();
  }

  set selectedPosition(String? position) {
    _selectedPosition = position;
    notifyListeners();
    fetchFilteredEmployees();
  }

  // Récupérer tous les employés
  Future<void> fetchEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _employees = await _employeeService.getAllEmployees();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Récupérer les employés filtrés
  Future<void> fetchFilteredEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _employees = await _employeeService.getFilteredEmployees(
        department: _selectedDepartment,
        position: _selectedPosition,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Récupérer les départements
  Future<void> fetchDepartments() async {
    try {
      _departments = await _employeeService.getDepartments();
      notifyListeners();
    } catch (e) {
      print('Erreur lors de la récupération des départements: $e');
    }
  }

  // Récupérer les positions
  Future<void> fetchPositions() async {
    try {
      _positions = await _employeeService.getPositions();
      notifyListeners();
    } catch (e) {
      print('Erreur lors de la récupération des positions: $e');
    }
  }

  // Réinitialiser les filtres
  void resetFilters() {
    _selectedDepartment = null;
    _selectedPosition = null;
    notifyListeners();
    fetchEmployees();
  }

  // Initialiser les données
  Future<void> initialize() async {
    await Future.wait([
      fetchEmployees(),
      fetchDepartments(),
      fetchPositions(),
    ]);
  }
}