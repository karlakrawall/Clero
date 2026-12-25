import '/components/clero_card.dart';
import '/components/clero_sheet.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

/// Shows where the hourly rates are on the payslip. The payslip is in German,
/// so its words are not translated.
class PayslipInfoSheet extends StatelessWidget {
  const PayslipInfoSheet({super.key});

  @override
  Widget build(BuildContext context) => CleroSheet(
        icon: Icons.lightbulb_outline_sharp,
        hasCross: true,
        children: [
          Text(
            'Look for the highlighted section on your payslip to find your '
            'hourly rate for vacation and salary.',
            textAlign: TextAlign.center,
            style: CleroText.body,
          ),
          CleroCard(
            rows: [
              _row(
                Text('Bezeichnung', style: CleroText.bodyBold),
                Text('Ansatz/Basis', style: CleroText.bodyBold),
              ),
              _row(
                Text('Ferienanteil', style: CleroText.body),
                const _HighlightedRate(number: 1, rate: '5.43'),
              ),
              _row(
                Text('Anzahl Stunden FCCM', style: CleroText.body),
                const _HighlightedRate(number: 2, rate: '45.67'),
              ),
            ],
          ),
          _legend(1, 'Vacation – Hourly Rate'),
          _legend(2, 'Salary – Hourly Rate'),
        ],
      );

  Widget _row(Widget name, Widget value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Expanded(child: name),
            const SizedBox(width: 12.0),
            value,
          ],
        ),
      );

  Widget _legend(int number, String text) => Row(
        children: [
          _NumberBadge(number),
          const SizedBox(width: 12.0),
          Expanded(child: Text(text, style: CleroText.body)),
        ],
      );
}

class _HighlightedRate extends StatelessWidget {
  const _HighlightedRate({required this.number, required this.rate});

  final int number;
  final String rate;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 116.0),
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: CleroColors.noticeTint,
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NumberBadge(number),
            const SizedBox(width: 12.0),
            Text(rate, style: CleroText.bodyBold),
          ],
        ),
      );
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.number);

  final int number;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 26.0, minHeight: 26.0),
        padding: const EdgeInsets.all(2.0),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: CleroColors.violet,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$number',
          style: CleroText.bodyBold.copyWith(
            fontSize: 14.0,
            height: 1.0,
            color: Colors.white,
          ),
        ),
      );
}
