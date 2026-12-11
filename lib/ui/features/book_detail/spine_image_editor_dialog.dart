import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../data/services/spine_image_editor.dart';
import '../../../l10n/context_localizations.dart';

class SpineImageEditorDialog extends StatefulWidget {
  const SpineImageEditorDialog({required this.sourceBytes, super.key});

  final Uint8List sourceBytes;

  @override
  State<SpineImageEditorDialog> createState() => _SpineImageEditorDialogState();
}

class _SpineImageEditorDialogState extends State<SpineImageEditorDialog> {
  Uint8List? _previewBytes;
  Timer? _previewTimer;
  int _previewRevision = 0;
  int _quarterTurns = 0;
  double _cropInset = 0;
  double _brightness = 1;
  double _saturation = 1;
  bool _previewError = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _renderPreview();
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    super.dispose();
  }

  Map<String, Object?> get _request => {
    'sourceBytes': widget.sourceBytes,
    'quarterTurns': _quarterTurns,
    'cropInset': _cropInset,
    'brightness': _brightness,
    'saturation': _saturation,
  };

  void _schedulePreview() {
    _previewTimer?.cancel();
    _previewTimer = Timer(
      const Duration(milliseconds: 220),
      () => _renderPreview(),
    );
  }

  Future<void> _renderPreview() async {
    final revision = ++_previewRevision;
    try {
      final bytes = await compute(processSpineImageMessage, _request);
      if (!mounted || revision != _previewRevision) return;
      setState(() {
        _previewBytes = bytes;
        _previewError = false;
      });
    } on FormatException {
      if (!mounted || revision != _previewRevision) return;
      setState(() => _previewError = true);
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final bytes = await compute(processSpineImageMessage, _request);
      if (mounted) Navigator.of(context).pop(bytes);
    } on FormatException {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.imageCouldNotBeEdited)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.editSpinePhoto),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 220,
                width: double.infinity,
                child: _previewError
                    ? Center(child: Text(l10n.imageCouldNotBeEdited))
                    : _previewBytes == null
                    ? const Center(child: CircularProgressIndicator())
                    : Image.memory(_previewBytes!, fit: BoxFit.contain),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: l10n.rotateSpinePhoto,
                    onPressed: _isSaving
                        ? null
                        : () {
                            setState(
                              () => _quarterTurns = (_quarterTurns + 3) % 4,
                            );
                            _schedulePreview();
                          },
                    icon: const Icon(Icons.rotate_left),
                  ),
                  IconButton(
                    tooltip: l10n.rotateSpinePhoto,
                    onPressed: _isSaving
                        ? null
                        : () {
                            setState(
                              () => _quarterTurns = (_quarterTurns + 1) % 4,
                            );
                            _schedulePreview();
                          },
                    icon: const Icon(Icons.rotate_right),
                  ),
                ],
              ),
              _AdjustmentSlider(
                label: l10n.spineCrop,
                valueLabel: '${(_cropInset * 100).round()}%',
                value: _cropInset,
                min: 0,
                max: 0.4,
                divisions: 20,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() => _cropInset = value);
                        _schedulePreview();
                      },
              ),
              _AdjustmentSlider(
                label: l10n.spineBrightness,
                valueLabel: '${(_brightness * 100).round()}%',
                value: _brightness,
                min: 0.5,
                max: 1.5,
                divisions: 20,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() => _brightness = value);
                        _schedulePreview();
                      },
              ),
              _AdjustmentSlider(
                label: l10n.spineSaturation,
                valueLabel: '${(_saturation * 100).round()}%',
                value: _saturation,
                min: 0,
                max: 2,
                divisions: 20,
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() => _saturation = value);
                        _schedulePreview();
                      },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSaving || _previewError ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(valueLabel),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
