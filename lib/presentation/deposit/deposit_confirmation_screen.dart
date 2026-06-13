import 'package:flutter/material.dart';

class DepositConfirmationScreen extends StatelessWidget {
  final String message;
  final bool successful;

  const DepositConfirmationScreen({
    Key? key,
    required this.message,
    this.successful = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Deposit')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                successful ? Icons.check_circle : Icons.error_outline,
                size: 96,
                color: successful ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headline6,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali ke Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
