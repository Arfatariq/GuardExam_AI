import 'package:flutter/material.dart';

class RiskUtils {
  static Color color(String level) {
    switch (level) {
      case 'HIGH':
        return const Color(0xFFE24B4A);
      case 'MEDIUM':
        return const Color(0xFFBA7517);
      default:
        return const Color(0xFF3B6D11);
    }
  }

  static Color bgColor(String level) {
    switch (level) {
      case 'HIGH':
        return const Color(0xFFFCEBEB);
      case 'MEDIUM':
        return const Color(0xFFFAEEDA);
      default:
        return const Color(0xFFEAF3DE);
    }
  }

  static Color avatarBg(String dept) {
    switch (dept) {
      case 'Computer Science':
        return const Color(0xFFE6F1FB);
      case 'Electrical Engineering':
        return const Color(0xFFE1F5EE);
      case 'Mechanical Engineering':
        return const Color(0xFFFAEEDA);
      default:
        return const Color(0xFFFBEAF0);
    }
  }

  static Color avatarFg(String dept) {
    switch (dept) {
      case 'Computer Science':
        return const Color(0xFF185FA5);
      case 'Electrical Engineering':
        return const Color(0xFF0F6E56);
      case 'Mechanical Engineering':
        return const Color(0xFF854F0B);
      default:
        return const Color(0xFF993556);
    }
  }

  static String deptShort(String dept) {
    switch (dept) {
      case 'Computer Science':
        return 'CS';
      case 'Electrical Engineering':
        return 'EE';
      case 'Mechanical Engineering':
        return 'ME';
      default:
        return 'BBA';
    }
  }

  static Color incidentColor(String type) {
    switch (type) {
      case 'cheating_attempt':
        return const Color(0xFFE24B4A);
      case 'copied_from_peer':
        return const Color(0xFFE24B4A);
      case 'mobile_phone_found':
        return const Color(0xFFBA7517);
      default:
        return const Color(0xFF5F5E5A);
    }
  }

  static String incidentLabel(String type) => type.replaceAll('_', ' ');
}