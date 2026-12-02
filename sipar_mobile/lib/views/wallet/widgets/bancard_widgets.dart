import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme.dart';
import '../../../models/bancard_models.dart';

class SavedCardsSection extends StatelessWidget {
  final List<BancardCard> cards;
  final bool isDark;
  final bool isBusy;
  final VoidCallback onAddCard;
  final ValueChanged<BancardCard> onDeleteCard;
  final ValueChanged<BancardCard> onPayWithCard;

  const SavedCardsSection({
    super.key,
    required this.cards,
    required this.isDark,
    required this.isBusy,
    required this.onAddCard,
    required this.onDeleteCard,
    required this.onPayWithCard,
  });

  @override
  Widget build(BuildContext context) {
    final textPrim = isDark ? const Color(0xFFF8FAFC) : SiparColors.dark;
    final textSec = isDark ? const Color(0xFF94A3B8) : SiparColors.gray;
    final cardBg = isDark ? const Color(0xFF18202F) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2B364B) : Colors.grey.shade200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mis tarjetas (${cards.length}/5)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: textPrim,
              ),
            ),
            if (cards.length < 5)
              TextButton.icon(
                onPressed: isBusy ? null : onAddCard,
                icon: const Icon(
                  LucideIcons.plus,
                  size: 16,
                  color: SiparColors.green,
                ),
                label: const Text(
                  'Agregar',
                  style: TextStyle(
                    color: SiparColors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (cards.isEmpty)
          GestureDetector(
            onTap: isBusy ? null : onAddCard,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SiparColors.green.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.creditCard,
                      color: SiparColors.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Agrega una tarjeta para recargar en 1 clic',
                          style: TextStyle(
                            color: textPrim,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'O usa QR Bancard al tocar "Agregar fondos"',
                          style: TextStyle(color: textSec, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cards.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final card = cards[index];
                return GestureDetector(
                  onTap: isBusy ? null : () => onPayWithCard(card),
                  child: Container(
                    width: 215,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderCol),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${card.brand} • ${card.cardType == 'debit' ? 'Débito' : 'Crédito'}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: SiparColors.green,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: isBusy ? null : () => onDeleteCard(card),
                              child: Icon(
                                LucideIcons.trash2,
                                size: 16,
                                color: textSec,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '•••• •••• •••• ${card.lastFour}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: textPrim,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Vence ${card.expirationDate}',
                              style: TextStyle(fontSize: 11, color: textSec),
                            ),
                            Text(
                              'Recargar',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: SiparColors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Comprobante conforme a restricciones de Bancard v1.25.1:
/// Muestra únicamente Fecha/Hora, shop_process_id, Importe y Descripción.
Future<void> showBancardReceiptDialog({
  required BuildContext context,
  required BancardPaymentReceipt receipt,
  required bool isDark,
}) {
  final bgDialog = isDark ? const Color(0xFF161E2E) : Colors.white;
  final textPrim = isDark ? Colors.white : SiparColors.dark;
  final textSec = isDark ? const Color(0xFF94A3B8) : SiparColors.gray;
  final dt = receipt.timestamp.toLocal();
  final dateStr =
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  final amountClean = receipt.amount.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => '.',
  );

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: bgDialog,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(
            receipt.isApproved ? LucideIcons.check : LucideIcons.x,
            color: receipt.isApproved ? SiparColors.green : SiparColors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              receipt.isApproved ? 'Pago confirmado' : 'Estado del pago',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textPrim,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _receiptRow('Fecha y Hora', dateStr, textSec, textPrim),
          _receiptRow(
            'N° de Pedido',
            '#${receipt.shopProcessId}',
            textSec,
            textPrim,
          ),
          _receiptRow('Importe', '$amountClean ₲', textSec, textPrim),
          _receiptRow(
            'Respuesta',
            receipt.responseDescription,
            textSec,
            textPrim,
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SiparColors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Aceptar'),
        ),
      ],
    ),
  );
}

Widget _receiptRow(String label, String value, Color labelCol, Color valCol) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: labelCol)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valCol,
            ),
          ),
        ),
      ],
    ),
  );
}
