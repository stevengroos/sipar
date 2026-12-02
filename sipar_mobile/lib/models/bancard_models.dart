enum BancardFlowType {
  singleBuy, // Pago ocasional + QR Bancard + PIX
  newCard, // Catastro de tarjeta
  charge3ds, // Verificación 3D Secure en pago con token
}

class BancardCard {
  final String aliasToken;
  final String maskedNumber;
  final String expirationDate;
  final String brand;
  final String cardId;
  final String cardType; // 'credit' | 'debit'

  const BancardCard({
    required this.aliasToken,
    required this.maskedNumber,
    required this.expirationDate,
    required this.brand,
    required this.cardId,
    required this.cardType,
  });

  factory BancardCard.fromJson(Map<String, dynamic> json) {
    return BancardCard(
      aliasToken: json['alias_token']?.toString() ?? '',
      maskedNumber: json['card_masked_number']?.toString() ?? '****',
      expirationDate: json['expiration_date']?.toString() ?? '--/--',
      brand: json['card_brand']?.toString() ?? 'Tarjeta',
      cardId: json['card_id']?.toString() ?? '',
      cardType: json['card_type']?.toString() ?? 'credit',
    );
  }

  String get lastFour {
    final clean = maskedNumber.replaceAll(' ', '');
    return clean.length >= 4 ? clean.substring(clean.length - 4) : clean;
  }
}

class BancardCheckoutSession {
  final String processId;
  final String baseUrl;
  final int? shopProcessId;

  const BancardCheckoutSession({
    required this.processId,
    required this.baseUrl,
    this.shopProcessId,
  });
}

class BancardPaymentReceipt {
  final int shopProcessId;
  final double amount;
  final String responseDescription;
  final String paymentStatus; // confirmed, approved, rejected, pending
  final DateTime timestamp;

  const BancardPaymentReceipt({
    required this.shopProcessId,
    required this.amount,
    required this.responseDescription,
    required this.paymentStatus,
    required this.timestamp,
  });

  bool get isApproved =>
      paymentStatus == 'confirmed' || paymentStatus == 'approved';
}
