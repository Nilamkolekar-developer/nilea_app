import 'package:flutter/material.dart';
import 'package:jewellery_app/views/screens/info/info_layout.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoLayout(
      title: 'Privacy',
      children: [
        InfoText(
          heading: 'What we save',
          text: 'When you order, we save your name, mobile number, address, '
              'the pieces you ordered and any note you write. If you create '
              'an account, we save your name and email. Your password is '
              'stored in a protected form that we cannot read.',
        ),
        InfoText(
          heading: 'Your location',
          text: 'We use your location only if you tap "Use my current '
              'location". It is sent to OpenStreetMap to find your address, '
              'and saved with your order so we can deliver it.',
        ),
        InfoText(
          heading: 'On your device',
          text: 'Your bag, wishlist, login and last delivery address are kept '
              'on your device. You can remove the address on the order page.',
        ),
        InfoText(
          heading: 'How we use it',
          text: 'We use your details to confirm, deliver and support your '
              'order. Reviews you write show your name and city in the shop '
              'after we approve them.',
        ),
        InfoText(
          heading: 'Your choice',
          text: 'Contact us if you want to see, correct or delete your '
              'details.',
        ),
      ],
    );
  }
}