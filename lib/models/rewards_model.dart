import 'package:jewellery_app/models/coupon_model.dart';

/// Discounts this customer gets by themselves. The server counts the orders.
class RewardsModel {
  const RewardsModel({
    required this.available,
    required this.firstPercent,
    required this.completed,
    required this.every,
    required this.percent,
  });

  /// Can be used now.
  final List<CouponModel> available;

  /// Off the first order. 0 is no offer.
  final int firstPercent;

  /// Orders that were delivered and kept.
  final int completed;

  /// After this many completed orders, one order has [percent] off.
  final int every;
  final int percent;

  bool get hasLoyalty => every > 0 && percent > 0;

  /// Completed orders since the last reward.
  int get progress => hasLoyalty ? completed % every : 0;

  factory RewardsModel.fromJson(Map<String, dynamic> json) => RewardsModel(
        available: [
          for (final item in json['rewards'] as List)
            CouponModel.fromJson(item as Map<String, dynamic>),
        ],
        firstPercent: json['firstPercent'] as int,
        completed: json['completed'] as int,
        every: json['every'] as int,
        percent: json['percent'] as int,
      );
}