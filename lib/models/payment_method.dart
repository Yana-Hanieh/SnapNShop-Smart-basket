enum PaymentBrand { visa, mastercard, applePay, googlePay }

class PaymentMethod {
  const PaymentMethod({required this.brand, required this.title, this.subtitle});

  final PaymentBrand brand;
  final String title;
  final String? subtitle;
}
