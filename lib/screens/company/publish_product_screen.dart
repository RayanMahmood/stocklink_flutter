import 'package:flutter/material.dart';
import '../../models/models.dart';
import 'product_form_screen.dart';

class PublishProductScreen extends StatelessWidget {
  final String supplierName;
  final VoidCallback? onBack;
  final Function(Product)? onProductPublished;

  const PublishProductScreen({
    super.key,
    this.supplierName = 'National Hardware Ltd',
    this.onBack,
    this.onProductPublished,
  });

  @override
  Widget build(BuildContext context) {
    return ProductFormScreen(
      onBack: onBack,
    );
  }
}
