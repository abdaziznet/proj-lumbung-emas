import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumbungemas/core/theme/app_colors.dart';
import 'package:lumbungemas/features/auth/presentation/providers/auth_provider.dart';
import 'package:lumbungemas/features/auth/presentation/providers/biometric_provider.dart';
import 'package:lumbungemas/features/portfolio/presentation/providers/portfolio_provider.dart';
import 'package:lumbungemas/features/pricing/presentation/providers/pricing_provider.dart';
import 'package:lumbungemas/shared/data/providers/dependency_injection.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure biometric is initialized
    Future.microtask(() {
      ref.read(biometricProvider.notifier).initializeBiometric();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final bioState = ref.watch(biometricProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.secondary,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.account_circle_outlined,
                              color: AppColors.primaryLight,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Akun Lumbung Emas',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          authState.user?.displayName ?? 'Pengaturan akun',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (authState.user?.email != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            authState.user?.email ?? '',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildSectionHeader(
                    title: 'Keamanan',
                    subtitle: 'Lindungi akun dan perangkat Anda',
                    icon: Icons.shield_outlined,
                  ),
                  const SizedBox(height: 18),

                  // Biometric Lock Card
                  _buildGlassCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                _getBiometricIcon(bioState.availableBiometrics),
                                color: AppColors.primaryLight,
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getBiometricTypeName(
                                      bioState.availableBiometrics,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textBody,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    bioState.isAvailable
                                        ? (bioState.isEnabled
                                              ? 'Biometric aktif'
                                              : 'Biometric tersedia')
                                        : 'Tidak didukung perangkat ini',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (bioState.isAvailable)
                              Switch(
                                value: bioState.isEnabled,
                                onChanged: (value) async {
                                  if (value) {
                                    // First, verify with biometric before enabling
                                    final isVerified = await ref
                                        .read(biometricProvider.notifier)
                                        .authenticate();

                                    if (!isVerified) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Verifikasi biometric gagal',
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }

                                    // Now enable biometric with session token
                                    final sessionToken = ref.read(
                                      authSessionTokenProvider,
                                    );
                                    final user = authState.user;
                                    if (sessionToken == null) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Session token tidak ditemukan',
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }
                                    if (user == null) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'User tidak ditemukan',
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }

                                    await ref
                                        .read(biometricProvider.notifier)
                                        .enableBiometric(sessionToken, user);
                                    ref
                                        .read(biometricProvider.notifier)
                                        .markSessionUnlocked();

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Biometric berhasil diaktifkan',
                                          ),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  } else {
                                    // Disable biometric
                                    await ref
                                        .read(biometricProvider.notifier)
                                        .disableBiometric();

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Biometric berhasil dinonaktifkan',
                                          ),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  }
                                },
                                activeThumbColor: AppColors.secondary,
                                activeTrackColor: AppColors.secondary
                                    .withValues(alpha: 0.25),
                              ),
                          ],
                        ),
                        if (bioState.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: AppColors.error,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      bioState.error!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Account Section
                  _buildSectionHeader(
                    title: 'Akun',
                    subtitle: 'Profil yang sedang digunakan',
                    icon: Icons.account_circle_outlined,
                  ),
                  const SizedBox(height: 18),

                  // Account Info Card
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          'Nama',
                          authState.user?.displayName ?? '-',
                        ),
                        const SizedBox(height: 14),
                        _buildInfoRow('Email', authState.user?.email ?? '-'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                  _buildSectionHeader(
                    title: 'Penyimpanan lokal',
                    subtitle: 'Kelola data portofolio di perangkat ini',
                    icon: Icons.phone_android_outlined,
                  ),
                  const SizedBox(height: 18),
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.055),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton.icon(
                            onPressed: authState.user == null
                                ? null
                                : () => _confirmDeleteLocalData(
                                    context,
                                    authState.user!.userId,
                                  ),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Hapus data lokal akun ini'),
                            style: TextButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              foregroundColor: AppColors.error,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.18),
                        ),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () => _showLogoutDialog(context, ref),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.error,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.logout_outlined),
                        label: const Text(
                          'Logout',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteLocalData(
    BuildContext context,
    String userId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data lokal?'),
        content: const Text(
          'Transaksi dan harga akun ini akan dihapus dari perangkat. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(localAppDatabaseProvider).deleteUserData(userId);
      ref.read(portfolioProvider.notifier).reset();
      await ref.read(pricingProvider.notifier).loadPrices();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data lokal akun berhasil dihapus.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data lokal: $error')),
      );
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 54,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textBody,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primaryDark, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textBody,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.09)),
      ),
      child: child,
    );
  }

  IconData _getBiometricIcon(List biometrics) {
    if (biometrics.isEmpty) {
      return Icons.fingerprint;
    }

    final types = biometrics.map((b) => b.toString()).toList();
    if (types.any((t) => t.contains('face'))) {
      return Icons.face;
    } else if (types.any((t) => t.contains('iris'))) {
      return Icons.remove_red_eye;
    }
    return Icons.fingerprint;
  }

  String _getBiometricTypeName(List biometrics) {
    if (biometrics.isEmpty) {
      return 'Biometric';
    }

    final types = biometrics.map((b) => b.toString()).toList();
    final hasFace = types.any((t) => t.contains('face'));
    final hasFingerprint = types.any((t) => t.contains('finger'));
    final hasIris = types.any((t) => t.contains('iris'));

    if (hasFace && hasFingerprint) {
      return 'Face ID & Fingerprint';
    }
    if (hasFace) return 'Face ID';
    if (hasIris) return 'Iris';
    if (hasFingerprint) return 'Fingerprint';
    return 'Biometric';
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
