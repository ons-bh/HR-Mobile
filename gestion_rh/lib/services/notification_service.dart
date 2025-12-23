import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/notification_model.dart';
import 'api_service.dart';

class NotificationService {
  final ApiService _apiService = ApiService();

  Future<List<AppNotification>> getNotifications() async {
    final response = await _apiService.get('/notifications');

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => AppNotification.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<void> markAsRead(String id) async {
    final response = await _apiService.put('/notifications/$id/read', {});

    if (response.statusCode != 200) {
      throw Exception('Failed to mark notification as read');
    }
  }

  Future<void> markAllAsRead() async {
    final response = await _apiService.put('/notifications/read-all', {});

    if (response.statusCode != 200) {
      throw Exception('Failed to mark all notifications as read');
    }
  }

  Future<int> getUnreadCount() async {
    final response = await _apiService.get('/notifications/unread-count');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['count'];
    } else {
      return 0;
    }
  }
}
