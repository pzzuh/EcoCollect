import 'package:ecocollect/app/router/app_routes.dart';
import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportSuccessScreen extends StatelessWidget {
  const ReportSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: EcoCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.check_circle, color: AppColors.green, size: 44),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Report submitted!',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Thanks for helping keep the community clean. We’ll review your report shortly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.subtext),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.go(AppRoutes.home),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                    child: const Text('Back to Home'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

