import 'package:flutter/material.dart';
import 'package:pharmacy_app_new/domain/entities/medicine.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Color nameColor;
  final Color quantityColor;
  final Color expiryColor;

  const MedicineCard({
    Key? key,
    required this.medicine,
    required this.onEdit,
    required this.onDelete,
    required this.nameColor,
    required this.quantityColor,
    required this.expiryColor,
  }) : super(key: key);

  bool get isExpired {
    final expiry = DateTime.tryParse(medicine.expiryDate);
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${medicine.name} - ${medicine.form} ${medicine.strength }",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: nameColor,
              ),
            ),
            const SizedBox(height: 4),
            Text("Barcode: ${medicine.barcode}", style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            Text("Quantity: ${medicine.quantity}",
                style: TextStyle(fontSize: 16, color: quantityColor)),
            const SizedBox(height: 4),
            Text(
              "Expiry: ${medicine.expiryDate}",
              style: TextStyle(
                  fontSize: 14, color: isExpired ? Colors.red : expiryColor),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
                IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
