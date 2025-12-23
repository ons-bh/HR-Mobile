import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class EmployeeService {
  final ApiService _apiService = ApiService();

  /// Récupère la liste de tous les employés
  Future<List<Employee>> getAllEmployees() async {
    try {
      final response = await _apiService.get('employees');
      
      if (response['success']) {
        final List<dynamic> employeesData = response['data'];
        return employeesData.map((data) => Employee.fromJson(data)).toList();
      } else {
        throw Exception('Échec de la récupération des employés');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération des employés: $e');
      rethrow;
    }
  }

  /// Récupère la liste des employés filtrés par département ou position
  Future<List<Employee>> getFilteredEmployees({String? department, String? position}) async {
    try {
      String endpoint = 'employees/filter';
      Map<String, String> queryParams = {};
      
      if (department != null && department.isNotEmpty) {
        queryParams['department'] = department;
      }
      
      if (position != null && position.isNotEmpty) {
        queryParams['position'] = position;
      }
      
      if (queryParams.isNotEmpty) {
        endpoint += '?' + Uri(queryParameters: queryParams).query;
      }
      
      final response = await _apiService.get(endpoint);
      
      if (response['success']) {
        final List<dynamic> employeesData = response['data'];
        return employeesData.map((data) => Employee.fromJson(data)).toList();
      } else {
        throw Exception('Échec de la récupération des employés filtrés');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération des employés filtrés: $e');
      rethrow;
    }
  }

  /// Récupère la liste des départements disponibles
  Future<List<String>> getDepartments() async {
    try {
      final response = await _apiService.get('employees/departments');
      
      if (response['success']) {
        final List<dynamic> departmentsData = response['data'];
        return departmentsData.map((data) => data.toString()).toList();
      } else {
        throw Exception('Échec de la récupération des départements');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération des départements: $e');
      rethrow;
    }
  }

  /// Récupère la liste des positions disponibles
  Future<List<String>> getPositions() async {
    try {
      final response = await _apiService.get('employees/positions');
      
      if (response['success']) {
        final List<dynamic> positionsData = response['data'];
        return positionsData.map((data) => data.toString()).toList();
      } else {
        throw Exception('Échec de la récupération des positions');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération des positions: $e');
      rethrow;
    }
  }
}