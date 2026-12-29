import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String code;
  final String discountType; // "percentage" or "flat" (or "fixed")
  final double discountValue;
  final double? minOrderValue;
  final bool isActive;
  final String? applicableCategory; // null = all products
  final String? applicableProduct;
  final int? maxUsesPerUser;
  final int? totalUsageLimit;
  final int currentUsageCount;
  final String applyTo; // "all", "specific"
  final String productType; // "kissan-fresh", "home-food", etc.
  final String description;
  final String visibility;
  final DateTime? startsAt;
  final DateTime? expiresAt;

  CouponModel({
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.minOrderValue,
    required this.isActive,
    this.applicableCategory,
    this.applicableProduct,
    this.maxUsesPerUser,
    this.totalUsageLimit,
    this.currentUsageCount = 0,
    required this.applyTo,
    required this.productType,
    this.description = '',
    this.visibility = 'public',
    this.startsAt,
    this.expiresAt,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      code: json['code'] ?? '',
      discountType: json['discountType'] ?? 'percentage',
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      minOrderValue: json['minOrderValue'] != null
          ? (json['minOrderValue']).toDouble()
          : null,
      isActive: json['isActive'] ?? false,
      applicableCategory: json['applicableCategory'],
      applicableProduct: json['applicableProduct'],
      maxUsesPerUser: json['maxUsesPerUser'] != null
          ? (json['maxUsesPerUser']).toInt()
          : null,
      totalUsageLimit: json['totalUsageLimit'] != null
          ? (json['totalUsageLimit']).toInt()
          : null,
      currentUsageCount: (json['currentUsageCount'] ?? 0).toInt(),
      applyTo: json['applyTo'] ?? 'all',
      productType: json['productType'] ?? 'kissan-fresh',
      description:
          json['description'] ??
          "Get ${(json['discountValue'] ?? 0).toInt()}${json['discountType'] == 'percentage' ? '%' : '₹'} off on your order",
      visibility: json['visibility'] ?? 'public',
      startsAt: _parseDate(json['startsAt']),
      expiresAt: _parseDate(json['expiresAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrderValue': minOrderValue,
      'isActive': isActive,
      'applicableCategory': applicableCategory,
      'applicableProduct': applicableProduct,
      'maxUsesPerUser': maxUsesPerUser,
      'totalUsageLimit': totalUsageLimit,
      'currentUsageCount': currentUsageCount,
      'applyTo': applyTo,
      'productType': productType,
      'description': description,
      'visibility': visibility,
      'startsAt': startsAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return DateTime.tryParse(value.toString());
  }
}
