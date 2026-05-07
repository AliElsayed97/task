import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/nfc_cubit.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NFC Scanner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<NfcCubit, NfcState>(
        listener: (context, state) {
          if (state is NfcScanSuccess) {
            // ScaffoldMessenger.of(
            //   context,
            // ).showSnackBar(SnackBar(content: Text('Scanned: ${state.data}')));

            Future.delayed(const Duration(seconds: 5), () {
              if (context.mounted) {
                context.read<NfcCubit>().resetScanState();
              }
            });
          } else if (state is NfcScanFailure) {
            // ScaffoldMessenger.of(context).showSnackBar(
            //   SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            // );
            Future.delayed(const Duration(seconds: 3), () {
              if (context.mounted) {
                context.read<NfcCubit>().resetScanState();
              }
            });
          } else if (state is NfcError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.orange,
              ),
            );
          }
        },

        builder: (context, state) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (state is NfcCheckingSupport || state is NfcInitial)
                    const CircularProgressIndicator(),

                  if (state is NfcSupportChecked && !state.isSupported)
                    _buildUnsupportedWidget(context),

                  if (state is NfcSupportChecked && state.isSupported)
                    _buildScanButton(context),

                  if (state is NfcScanning) _buildScanningWidget(),

                  if (state is NfcScanSuccess)
                    _buildResultWidget(context, state.data, Colors.green),

                  if (state is NfcScanFailure)
                    _buildResultWidget(context, state.error, Colors.red),

                  if (state is NfcError && state is! NfcScanFailure)
                    _buildResultWidget(context, state.message, Colors.orange),

                  if (state is NfcHistoryLoading ||
                      state is NfcHistoryLoaded ||
                      state is NfcHistoryEmpty ||
                      state is NfcHistoryCleared)
                    _buildScanButton(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUnsupportedWidget(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.nfc, size: 48, color: Colors.red),
          const SizedBox(height: 10),
          const Text(
            'This device does not support NFC',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<NfcCubit>().checkNfcSupport();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildScanButton(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () => context.read<NfcCubit>().scanNfc(),
          icon: const Icon(Icons.nfc, size: 24),
          label: const Text('Scan NFC Tag', style: TextStyle(fontSize: 18)),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Hold phone near NFC tag',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildScanningWidget() {
    return const Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Bring NFC tag close to device...'),
            SizedBox(height: 8),
            Text(
              'Hold steady until scan completes',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultWidget(BuildContext context, String text, Color color) {
    return Card(
      elevation: 4,
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              color == Colors.green ? Icons.check_circle : Icons.error,
              color: color,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final cubit = context.read<NfcCubit>();
                cubit.resetScanState();
                cubit.checkNfcSupport();
              },
              child: const Text('Scan Again'),
            ),
          ],
        ),
      ),
    );
  }
}
