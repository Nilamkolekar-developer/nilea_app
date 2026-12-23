/// Your shop's details. Fill these in before customers use the app.
/// Anything left empty ('') is not shown to customers.
class ShopInfo {
  /// 10 digits, without +91.
  static const String phone = '9730584425';
  static const String whatsapp = '9730584425';
  static const String email = 'nilamkolekar26@gmail.com';

  /// Example: '12 MG Road, Pune 411001'
  static const String address = 'shivtejnagar,pimpari chinchwad,411018';

  /// Example: 'Monday to Saturday, 10 am to 7 pm'
  static const String timings = 'Monday to Saturday, 10 am to 7 pm';

  /// Only the name, without @.
  static const String instagram = 'nilea_jewellery';

  /// Example: '₹50 for each order. Free above ₹999.'
  static const String deliveryCharge = '₹50 for each order. Free above ₹999.';

  /// Example: '4 to 7 working days'
  static const String deliveryTime = '4 to 7 working days';

  /// Example: 'You can return a piece within 7 days if it is unused and in
  /// its original packing.'
  static const String returnRule = 'You can return a piece within 7 days if it is unused and in its original packing.';

  /// Example: 'We send the money back within 5 working days after we receive
  /// the piece.'
  static const String refundRule = 'We send the money back within 5 working days after we receive the piece.';

  /// What is still empty. Shown only while testing the app.
  static List<String> get missing => [
        if (phone.isEmpty) 'phone',
        if (whatsapp.isEmpty) 'whatsapp',
        if (email.isEmpty) 'email',
        if (address.isEmpty) 'address',
        if (timings.isEmpty) 'timings',
        if (instagram.isEmpty) 'instagram',
        if (deliveryCharge.isEmpty) 'deliveryCharge',
        if (deliveryTime.isEmpty) 'deliveryTime',
        if (returnRule.isEmpty) 'returnRule',
        if (refundRule.isEmpty) 'refundRule',
      ];
}