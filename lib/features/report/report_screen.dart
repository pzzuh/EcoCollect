import 'dart:typed_data';

import 'package:ecocollect/app/router/app_routes.dart';
import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/report_draft.dart';
import '../../state/connectivity_provider.dart';
import '../../state/report_queue_provider.dart';
import '../../state/rewards_provider.dart';
import '../../state/settings_provider.dart';

enum LocationMode { auto, manual }

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _picker = ImagePicker();
  final _descController = TextEditingController();
  final _manualLocationController = TextEditingController();

  LocationMode _locationMode = LocationMode.auto;
  bool _gettingLocation = false;
  String _autoLocation = '123 Main St, Community A';
  bool _submitting = false;

  final List<XFile> _photos = [];

  @override
  void dispose() {
    _descController.dispose();
    _manualLocationController.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    if (_photos.length >= 5) return;

    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null) return;
    setState(() => _photos.add(image));
  }

  void _removePhotoAt(int index) {
    setState(() => _photos.removeAt(index));
  }

  Future<void> _refreshLocation() async {
    setState(() => _gettingLocation = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    setState(() {
      _autoLocation = _autoLocation == '123 Main St, Community A'
          ? 'Community A, Block 5'
          : '123 Main St, Community A';
      _gettingLocation = false;
    });
  }

  String? _validate() {
    if (_photos.isEmpty) return 'Please add at least 1 photo.';
    if (_descController.text.trim().isEmpty) return 'Please add a description.';
    if (_locationMode == LocationMode.manual &&
        _manualLocationController.text.trim().isEmpty) {
      return 'Please enter a manual location.';
    }
    return null;
  }

  Future<void> _submit() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final offline = ref.read(isOfflineProvider);
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 1100));

    if (!mounted) return;

    if (offline) {
      final locationText = _locationMode == LocationMode.auto
          ? _autoLocation
          : _manualLocationController.text.trim();
      await ref
          .read(reportQueueProvider.notifier)
          .enqueue(
            description: _descController.text.trim(),
            locationMode: _locationMode == LocationMode.manual
                ? ReportLocationMode.manual
                : ReportLocationMode.auto,
            locationText: locationText,
            photoPaths: _photos.map((p) => p.path).toList(),
          );
      if (!mounted) return;

      setState(() => _submitting = false);
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saved offline',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
              const SizedBox(height: 6),
              const Text(
                'Report saved. Will auto-submit when internet is restored.',
                style: TextStyle(color: AppColors.subtext),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _sendSmsConfirmation();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.green,
                      ),
                      child: const Text('SMS confirmation'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = false);
    await ref.read(rewardsProvider.notifier).addPoints(25);
    if (!mounted) return;
    context.push(AppRoutes.reportSuccess);
  }

  Future<void> _sendSmsConfirmation() async {
    final smsNumber = ref.read(settingsProvider).smsNumber.replaceAll(' ', '');
    final body = Uri.encodeComponent(
      'EcoCollect: Your report has been saved and will be submitted when online. Thank you for keeping the community clean.',
    );
    final uri = Uri.parse('sms:$smsNumber?body=$body');
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    final offline = ref.watch(isOfflineProvider);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Report Dumping', style: titleStyle),
              const SizedBox(height: 6),
              const Text(
                'Help us keep the community clean',
                style: TextStyle(color: AppColors.subtext),
              ),
              const SizedBox(height: 18),
              const Text(
                'Upload Photos',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              _PhotoPicker(
                photos: _photos,
                onAdd: _addPhotos,
                onRemoveAt: _removePhotoAt,
              ),
              const SizedBox(height: 18),
              const Text(
                'Location',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              _LocationModeToggle(
                value: _locationMode,
                onChanged: (m) => setState(() => _locationMode = m),
              ),
              const SizedBox(height: 10),
              if (_locationMode == LocationMode.auto)
                EcoCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _autoLocation,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _gettingLocation ? null : _refreshLocation,
                          icon: _gettingLocation
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                          label: const Text('Refresh Location'),
                        ),
                      ),
                    ],
                  ),
                )
              else
                TextField(
                  controller: _manualLocationController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.edit_location_alt_outlined),
                    hintText: 'Type location manually',
                  ),
                ),
              const SizedBox(height: 18),
              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Describe the illegal dumping incident...',
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: null,
                        icon: Icon(
                          offline ? Icons.cloud_off : Icons.cloud_done,
                        ),
                        label: Text(offline ? 'Offline Mode' : 'Online'),
                      ),
                      FilledButton(
                        onPressed: _submitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                        ),
                        child: const Text('Submit Report'),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
        if (_submitting)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.20),
              ),
              child: const Center(
                child: EcoCard(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Submitting...',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LocationModeToggle extends StatelessWidget {
  const _LocationModeToggle({required this.value, required this.onChanged});

  final LocationMode value;
  final ValueChanged<LocationMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == LocationMode.auto;
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => onChanged(LocationMode.auto),
            style: FilledButton.styleFrom(
              backgroundColor: selected ? AppColors.green : Colors.white,
              foregroundColor: selected ? Colors.white : AppColors.text,
              side: selected
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.border),
            ),
            icon: const Icon(Icons.near_me),
            label: const Text('Auto-Detect'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => onChanged(LocationMode.manual),
            style: FilledButton.styleFrom(
              backgroundColor: !selected ? AppColors.green : Colors.white,
              foregroundColor: !selected ? Colors.white : AppColors.text,
              side: !selected
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.border),
            ),
            icon: const Icon(Icons.location_on_outlined),
            label: const Text('Manual'),
          ),
        ),
      ],
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.photos,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final List<XFile> photos;
  final VoidCallback onAdd;
  final void Function(int index) onRemoveAt;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return EcoCard(
        padding: const EdgeInsets.all(16),
        onTap: onAdd,
        child: Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(
                Icons.photo_camera_outlined,
                size: 34,
                color: AppColors.subtext,
              ),
              SizedBox(height: 10),
              Text(
                'Tap to upload photos',
                style: TextStyle(color: AppColors.subtext),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: photos.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FutureBuilder<Uint8List>(
                    future: photos[index].readAsBytes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        );
                      }
                      return Container(
                        color: AppColors.mint,
                        child: const Center(
                          child: Icon(Icons.image, color: AppColors.green, size: 32),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: InkWell(
                    onTap: () => onRemoveAt(index),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: photos.length >= 5 ? null : onAdd,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text('Upload Photos (${photos.length}/5)'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
