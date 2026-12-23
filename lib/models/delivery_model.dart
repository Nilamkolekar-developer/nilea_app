/// Delivery charge, as set on the server.
class DeliveryModel {
  const DeliveryModel({this.isSet = false, this.fee = 0, this.freeFrom = 0});

  /// False until the shop has decided a charge.
  final bool isSet;
  final int fee;

  /// Orders of this amount or more are delivered free. 0 means never.
  final int freeFrom;

  int chargeFor(int itemsTotal) {
    final isFree = freeFrom > 0 && itemsTotal >= freeFrom;
    return itemsTotal == 0 || isFree ? 0 : fee;
  }

  factory DeliveryModel.fromJson(Map<String, dynamic>? json) => json == null
      ? const DeliveryModel()
      : DeliveryModel(
          isSet: json['isSet'] as bool,
          fee: json['fee'] as int,
          freeFrom: json['freeFrom'] as int,
        );
}