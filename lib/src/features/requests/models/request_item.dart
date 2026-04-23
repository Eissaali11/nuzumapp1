import 'package:flutter/material.dart';

enum RequestStatus { pending, approved, rejected }

enum RequestCategory { all, pending, approved, rejected }

enum RequestSort { newest, oldest }

class RequestItem {
  const RequestItem({
    required this.id,
    required this.requestType,
    required this.type,
    required this.date,
    required this.amount,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String id;
  final String requestType;
  final String type;
  final DateTime date;
  final String? amount;
  final RequestStatus status;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  String get amountLabel => amount ?? '-';
}
