import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../painters/radar_painter.dart';
import '../services/ml_service.dart';
import '../services/location_service.dart';
import '../services/scan_service.dart';
import '../models/scan_result_model.dart';
import '../utils/pest_info.dart';
import '../utils/app_localizations.dart';
import 'deterrence_screen.dart';

class PestDetectionScreen extends StatefulWidget {
  const PestDetectionScreen({Key? key}) : super(key: key);

  @override
  State<PestDetectionScreen> createState() => _PestDetectionScreenState();
}

class _PestDetectionScreenState extends State<PestDetectionScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _radarController;
  late AnimationController _pulseController;

  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  final MLService _mlService = MLService();
  final LocationService _locationService = LocationService();
  final ScanService _scanService = ScanService();

  // Recording state
  bool _isRecording = false;
  bool _isProcessing = false;
  bool _isInitialized = false;
  int _recordingDuration = 0;
  static const int maxDuration = 12;
  Timer? _recordingTimer;
  String? _recordingPath;
  List<PestBlip> _pestBlips = [];

  // Upload state
  String? _selectedFilePath;
  String? _selectedFileName;

  // Common state
  List<DetectedPest> _detectedPests = [];
  bool _lowConfidenceDetection = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _radarController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _initialize();
  }

  Future<void> _initialize() async {
    await _initializeAudioRecorder();
    await _mlService.loadModel();
    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _initializeAudioRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission is required')),
        );
      }
      return;
    }
    await _audioRecorder.openRecorder();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _radarController.dispose();
    _pulseController.dispose();
    _recordingTimer?.cancel();
    _audioRecorder.closeRecorder();
    _mlService.dispose();
    super.dispose();
  }

  // ==================== RECORDING METHODS ====================

  Future<void> _startRecording() async {
    if (!_isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait, initializing...')),
      );
      return;
    }

    try {
      final directory = await getTemporaryDirectory();
      _recordingPath =
          '${directory.path}/bug_beat_recording_${DateTime.now().millisecondsSinceEpoch}.wav';

      await _audioRecorder.startRecorder(
        toFile: _recordingPath,
        codec: Codec.pcm16WAV,
      );

      setState(() {
        _isRecording = true;
        _recordingDuration = 0;
        _pestBlips = [];
        _detectedPests = [];
        _lowConfidenceDetection = false;
      });

      _pulseController.repeat();

      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordingDuration++;
        });

        if (_recordingDuration >= maxDuration) {
          _stopRecording();
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error starting recording: $e')));
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    await _audioRecorder.stopRecorder();
    _pulseController.stop();

    setState(() {
      _isRecording = false;
      _isProcessing = true;
    });

    await _processAudio(_recordingPath!, isRecorded: true);
  }

  // ==================== UPLOAD METHODS ====================

  Future<void> _pickAudioFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['wav', 'mp3', 'm4a', 'aac', 'ogg'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFilePath = result.files.single.path;
          _selectedFileName = result.files.single.name;
          _detectedPests = [];
          _lowConfidenceDetection = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Selected: $_selectedFileName'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _processUploadedFile() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an audio file first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!_isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait, initializing...')),
      );
      return;
    }

    // Check file size
    try {
      final file = File(_selectedFilePath!);
      final fileSize = await file.length();
      final fileSizeMB = fileSize / (1024 * 1024);

      if (fileSizeMB > 10) {
        throw Exception('File too large. Maximum size is 10MB.');
      }

      setState(() {
        _isProcessing = true;
        _detectedPests = [];
      });

      await _processAudio(_selectedFilePath!, isRecorded: false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // ==================== COMMON PROCESSING ====================

  Future<void> _processAudio(
    String audioPath, {
    required bool isRecorded,
  }) async {
    try {
      final pests = await _mlService.predictFromAudio(audioPath);

      if (pests.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('No pests detected')));
        }
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      // Check confidence threshold (63%)
      final topPest = pests.first;
      if (topPest.confidence < 0.63) {
        setState(() {
          _isProcessing = false;
          _lowConfidenceDetection = true;
        });
        return;
      }

      // Generate pest blips for radar (only for recorded audio)
      if (isRecorded) {
        final random = math.Random();
        final blips = pests.asMap().entries.map((entry) {
          return PestBlip(
            distance: 0.4 + random.nextDouble() * 0.4,
            angle: (entry.key / pests.length) * 2 * math.pi,
            confidence: entry.value.confidence,
            pulseScale: 1.0,
          );
        }).toList();

        setState(() {
          _pestBlips = blips;
        });
      }

      setState(() {
        _detectedPests = pests;
        _isProcessing = false;
      });

      // Save to database
      await _saveScanResult(pests, isRecorded);

      // Show results dialog for both recorded and uploaded files
      _showResultsDialog();
    } catch (e) {
      if (mounted) {
        // Show simple error snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing audio: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _saveScanResult(
    List<DetectedPest> pests,
    bool isRecorded,
  ) async {
    final position = await _locationService.getCurrentLocation();

    await _scanService.saveScanResult(
      detectedPests: pests,
      latitude: position?.latitude ?? 0.0,
      longitude: position?.longitude ?? 0.0,
      address: isRecorded
          ? _locationService.getAddressFromCoordinates(
              position?.latitude ?? 0.0,
              position?.longitude ?? 0.0,
            )
          : 'Uploaded file: $_selectedFileName',
      recordingDuration: isRecorded ? _recordingDuration.toDouble() : 12.0,
    );
  }

  void _showResultsDialog() {
    final localizations = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);

        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.analytics, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(localizations.detectionResults),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._detectedPests.asMap().entries.map((entry) {
                  final index = entry.key;
                  final pest = entry.value;
                  final pestInfo = PestDatabase.getInfo(pest.pestType);
                  final isBeneficial = pest.isBeneficial;
                  final bgColor = isBeneficial
                      ? Colors.green.shade50
                      : Colors.red.shade50;
                  final borderColor = isBeneficial ? Colors.green : Colors.red;
                  final icon = pestInfo != null
                      ? PestDatabase.getIconForCategory(pestInfo.category)
                      : '🐛';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(color: borderColor, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with rank and icon
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: borderColor,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(icon, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pestInfo?.englishName ?? pest.displayName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: borderColor.shade900,
                                    ),
                                  ),
                                  if (pestInfo != null)
                                    Text(
                                      pestInfo.scientificName,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // Confidence badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: borderColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                pest.confidencePercentage,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Warning message
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isBeneficial
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                isBeneficial ? '✅' : '⚠️',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isBeneficial
                                      ? 'BENEFICIAL - Do NOT kill! ${pestInfo?.role ?? ""}'
                                      : 'HARMFUL PEST - Control recommended',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: isBeneficial
                                        ? Colors.green.shade900
                                        : Colors.red.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localizations.close),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Navigate to deterrent screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DeterrenceScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.pest_control),
              label: Text(localizations.deterIt),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(localizations.done),
            ),
          ],
        );
      },
    );
  }

  // ==================== UI BUILDERS ====================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.pestDetection),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.primary,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
          tabs: [
            Tab(icon: const Icon(Icons.radar), text: localizations.recordLive),
            Tab(
              icon: const Icon(Icons.upload_file),
              text: localizations.uploadFile,
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildRecordingTab(theme), _buildUploadTab(theme)],
      ),
    );
  }

  Widget _buildRecordingTab(ThemeData theme) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Radar display
                    AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Radar canvas
                          AnimatedBuilder(
                            animation: _radarController,
                            builder: (context, child) {
                              return RepaintBoundary(
                                child: CustomPaint(
                                  size: const Size(300, 300),
                                  painter: RadarPainter(
                                    rotation: _radarController.value,
                                    isActive: _isRecording,
                                    pestBlips: _pestBlips,
                                  ),
                                  isComplex: true,
                                  willChange: true,
                                ),
                              );
                            },
                          ),

                          // Pulsing microphone when recording
                          if (_isRecording)
                            AvatarGlow(
                              glowColor: theme.colorScheme.primary,
                              duration: const Duration(milliseconds: 1500),
                              repeat: true,
                              animate: _isRecording,
                              child: CircleAvatar(
                                radius: 30,
                                backgroundColor: theme.colorScheme.primary
                                    .withOpacity(0.3),
                                child: const Icon(
                                  Icons.mic,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),

                          // Processing indicator
                          if (_isProcessing)
                            CircularProgressIndicator(
                              color: theme.colorScheme.primary,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Status text
                    Text(
                      _getRecordingStatusText(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    // Low confidence warning message
                    if (_lowConfidenceDetection)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          border: Border.all(color: Colors.orange, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Could not determine pest with confidence.\nPlease record again.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.orange.shade900,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Recording timer
                    if (_isRecording)
                      Text(
                        '$_recordingDuration / $maxDuration seconds',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Control button
          Padding(
            padding: const EdgeInsets.all(24),
            child: ElevatedButton(
              onPressed: _isProcessing
                  ? null
                  : (_isRecording ? _stopRecording : _startRecording),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 48,
                ),
                backgroundColor: _isRecording
                    ? Colors.red
                    : theme.colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_isRecording ? Icons.stop : Icons.mic, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    _isRecording ? 'Stop Recording' : 'Start Scanning',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadTab(ThemeData theme) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info card
            Card(
              elevation: 0,
              color: theme.colorScheme.primaryContainer.withOpacity(0.5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Upload Audio Instructions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Supported formats: WAV, MP3, M4A, AAC, OGG\n'
                      '• Required duration: 12 seconds (better predictions)\n'
                      '• Maximum file size: 10MB\n'
                      '• Clear audio works best',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onBackground.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // File selection card
            if (_selectedFilePath == null)
              _buildFileSelectionCard(theme)
            else
              _buildSelectedFileCard(theme),

            const SizedBox(height: 24),

            // Process button
            if (_selectedFilePath != null)
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : _processUploadedFile,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.analytics),
                label: Text(
                  _isProcessing ? 'Processing...' : 'Analyze Audio',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Low confidence warning message
            if (_lowConfidenceDetection)
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  border: Border.all(color: Colors.orange, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Could not determine pest with confidence.\nPlease record again or try a different file.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Results section
            if (_detectedPests.isNotEmpty) ...[
              Text(
                'Detection Results',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ..._detectedPests.asMap().entries.map((entry) {
                final index = entry.key;
                final pest = entry.value;
                return _buildPestResultCard(
                  theme: theme,
                  rank: index + 1,
                  pest: pest,
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFileSelectionCard(ThemeData theme) {
    return GestureDetector(
      onTap: _pickAudioFile,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          border: Border.all(
            color: theme.colorScheme.primary.withOpacity(0.5),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          borderRadius: BorderRadius.circular(16),
          color: theme.colorScheme.primaryContainer.withOpacity(0.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_upload,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Tap to Select Audio File',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'WAV, MP3, M4A, AAC, OGG',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onBackground.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedFileCard(ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.audio_file,
                color: theme.colorScheme.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedFileName ?? 'Unknown file',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ready to analyze',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _pickAudioFile,
              icon: const Icon(Icons.change_circle),
              tooltip: 'Change file',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPestResultCard({
    required ThemeData theme,
    required int rank,
    required DetectedPest pest,
  }) {
    final confidencePercent = (pest.confidence * 100).toStringAsFixed(1);
    final color = rank == 1
        ? Colors.amber
        : rank == 2
        ? Colors.grey[400]
        : Colors.brown[300];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Pest info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pest.pestType,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Confidence: $confidencePercent%',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            // Confidence bar
            SizedBox(
              width: 60,
              child: Column(
                children: [
                  Text(
                    confidencePercent,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: pest.confidence,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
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

  String _getRecordingStatusText() {
    if (_isProcessing) return 'Processing audio...';
    if (_isRecording) return 'Recording... Listening for pests';
    if (_detectedPests.isNotEmpty) return 'Scan complete!';
    return 'Tap to start scanning';
  }
}
