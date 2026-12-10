

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';

import 'diarization_page.dart';
import 'benchmark_page.dart';
import 'wafi_database.dart';
import 'wafi_parser.dart';

void main() {
  runApp(const WafiApp());
}

TranscribeOptions buildExampleTranscribeOptions({
  required bool enableVad,
  required String? vadModelPath,
  bool tokenTimestamps = false,
  WhisperPerformanceMode? performanceMode,
}) {
  if (enableVad && vadModelPath == null) {
    throw StateError('The VAD model is not available.');
  }

  final options = TranscribeOptions(
    language: 'ar',
    tokenTimestamps: tokenTimestamps,
    enableVad: enableVad,
    vadModelPath: enableVad ? vadModelPath : null,
  );

  return performanceMode == null
      ? options
      : options.withPerformanceMode(performanceMode);
}

// ==========================================
// تطبيق وافي
// ==========================================

class WafiApp extends StatelessWidget {
  const WafiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'وافي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B45),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9F7),
        useMaterial3: true,
        fontFamily: 'Arial',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: WafiHomePage(),
      ),
    );
  }
}

// ==========================================
// الصفحة الرئيسية
// ==========================================

class WafiHomePage extends StatelessWidget {
  const WafiHomePage({super.key});

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature: سيتم تفعيل هذه الخدمة قريباً'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'وافي',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _comingSoon(context, 'الإعدادات'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'مرحباً بك 👋',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'مساعدك المحاسبي في إدارة البقالة',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF176B45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إجمالي الديون المستحقة',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '0 ريال',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'سيظهر الإجمالي بعد تفعيل الحسابات',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TranscriptionPage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 25),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F2E9),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFB8D9C2),
                  ),
                ),
                child: const Column(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Color(0xFF176B45),
                      child: Icon(
                        Icons.mic,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'تحدث مع وافي',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF176B45),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'اضغط هنا للتحدث وتسجيل صوتك',
                      style: TextStyle(
                        color: Color(0xFF52745A),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'إدارة الحسابات',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _menuCard(context, Icons.people_alt_outlined, 'العملاء'),
                _menuCard(context, Icons.receipt_long_outlined, 'تسجيل دين'),
                _menuCard(context, Icons.payments_outlined, 'تسجيل سداد'),
                _menuCard(context, Icons.bar_chart_outlined, 'التقارير'),
              ],
            ),

            const SizedBox(height: 25),

            Center(
              child: Text(
                'وافي | مساعدك المحاسبي',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    IconData icon,
    String title,
  ) {
    return InkWell(
      onTap: () => _comingSoon(context, title),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: const Color(0xFF176B45),
              size: 30,
            ),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// شاشة التسجيل والتحويل الصوتي
// ==========================================

class TranscriptionPage extends StatefulWidget {
  const TranscriptionPage({super.key});

  @override
  State<TranscriptionPage> createState() =>
      _TranscriptionPageState();
}

class _TranscriptionPageState extends State<TranscriptionPage> {
  static const _whisperModelName = 'ggml-tiny.bin';

  static final _whisperModelUrl = Uri.parse(
    'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/'
    'ggml-tiny.bin',
  );

  static const _vadModelName = 'ggml-silero-v6.2.0.bin';

  static final _vadModelUrl = Uri.parse(
    'https://huggingface.co/ggml-org/whisper-vad/resolve/main/'
    'ggml-silero-v6.2.0.bin',
  );

  final _modelManager = WhisperModelManager();
  final _recorder = WhisperRecorder();
  final _samples = <double>[];

  WhisperEngine? _engine;
  WhisperTask? _task;
  WhisperStreamTask? _streamTask;

  StreamSubscription<RecordingChunk>? _recordingSubscription;
  StreamSubscription<int>? _progressSubscription;
  StreamSubscription<WhisperStreamUpdate>? _streamSubscription;

  String _status = 'جاري البحث عن النماذج المحملة...';
  String _confirmedTranscript = '';
  String _partialTranscript = '';

  String? _error;
  String? _vadModelPath;
  String? _saveMessage;

  double? _downloadProgress;

  int _transcriptionProgress = 0;

  bool _isDownloading = false;
  bool _isLoading = false;
  bool _isRecording = false;
  bool _isTranscribing = false;
  bool _isStartingLive = false;
  bool _isLiveTranscribing = false;
  bool _hasModels = false;
  bool _enableVad = true;
  bool _isSaving = false;
  bool _isSaved = false;

  WafiOperation? _parsedOperation;

  WhisperPerformanceMode _performanceMode =
      WhisperPerformanceMode.balanced;

  bool get _isBusy =>
      _isDownloading ||
      _isLoading ||
      _isTranscribing ||
      _isStartingLive;

  @override
  void initState() {
    super.initState();
    unawaited(_findAndLoadModels());
  }

  // ==========================================
  // البحث عن النماذج
  // ==========================================

  Future<void> _findAndLoadModels() async {
    try {
      final whisperModel =
          await _modelManager.find(_whisperModelName);

      final vadModel =
          await _modelManager.find(_vadModelName);

      if (!mounted) return;

      if (whisperModel == null || vadModel == null) {
        final missing =
            whisperModel == null && vadModel == null
                ? 'نموذج Whisper ونموذج VAD'
                : whisperModel == null
                    ? 'نموذج Whisper العربي'
                    : 'نموذج VAD';

        setState(() {
          _status = 'يجب تحميل $missing للبدء.';
          _hasModels = false;
          _vadModelPath = null;
        });

        return;
      }

      setState(() {
        _hasModels = true;
        _vadModelPath = vadModel.path;
      });

      await _loadModel(whisperModel.path);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _hasModels = false;
        _vadModelPath = null;
      });

      _showError('تعذر البحث عن النماذج', error);
    }
  }

  // ==========================================
  // تحميل النماذج
  // ==========================================

  Future<void> _downloadModels() async {
    setState(() {
      _isDownloading = true;
      _downloadProgress = null;
      _error = null;
      _status = 'جاري التحقق من النماذج المطلوبة...';
    });

    try {
      if (await _modelManager.find(_whisperModelName) == null) {
        await _downloadModel(
          _whisperModelUrl,
          _whisperModelName,
        );

        if (!mounted) return;
      }

      if (await _modelManager.find(_vadModelName) == null) {
        await _downloadModel(
          _vadModelUrl,
          _vadModelName,
        );

        if (!mounted) return;
      }

      final whisperModel =
          await _modelManager.find(_whisperModelName);

      final vadModel =
          await _modelManager.find(_vadModelName);

      if (whisperModel == null || vadModel == null) {
        throw StateError('لم يتم العثور على أحد النماذج المحملة.');
      }

      if (!mounted) return;

      setState(() {
        _isDownloading = false;
        _downloadProgress = null;
        _hasModels = true;
        _vadModelPath = vadModel.path;
      });

      await _loadModel(whisperModel.path);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isDownloading = false;
        _downloadProgress = null;
        _hasModels = false;
        _vadModelPath = null;
      });

      _showError('فشل تحميل النماذج', error);
    }
  }

  Future<void> _downloadModel(
    Uri url,
    String name,
  ) async {
    if (mounted) {
      setState(() {
        _downloadProgress = null;
        _status = 'جاري تحميل $name...';
      });
    }

    await for (final progress
        in _modelManager.download(url, name)) {
      if (!mounted) return;

      setState(() {
        _downloadProgress = progress.fraction;
      });
    }
  }

  // ==========================================
  // تشغيل Whisper
  // ==========================================

  Future<void> _loadModel(String path) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _status = 'جاري تشغيل نموذج Whisper...';
    });

    try {
      final engine = await WhisperEngine.load(path);

      if (!mounted) {
        engine.dispose();
        return;
      }

      _engine?.dispose();

      setState(() {
        _engine = engine;
        _isLoading = false;
        _status = 'النماذج جاهزة. يمكنك التسجيل باللغة العربية.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _vadModelPath = null;
      });

      _showError('تعذر تشغيل النموذج', error);
    }
  }

  // ==========================================
  // بدء التسجيل
  // ==========================================

  Future<void> _startRecording() async {
    if (_engine == null) return;

    try {
      final granted = await _recorder.requestPermission();

      if (!granted) {
        throw StateError('لم يتم السماح باستخدام الميكروفون.');
      }

      _samples.clear();

      final stream = await _recorder.start();

      _recordingSubscription = stream.listen(
        (chunk) => _samples.addAll(chunk.samples),
        onError: (Object error) {
          if (mounted) {
            _showError('فشل التسجيل', error);
          }
        },
      );

      if (!mounted) return;

      setState(() {
        _isRecording = true;
        _confirmedTranscript = '';
        _partialTranscript = '';
        _parsedOperation = null;
        _saveMessage = null;
        _isSaved = false;
        _error = null;
        _status = 'جاري التسجيل... اضغط إيقاف عند الانتهاء.';
      });
    } catch (error) {
      _showError('تعذر بدء التسجيل', error);
    }
  }

  // ==========================================
  // إيقاف التسجيل وتحويل الصوت
  // ==========================================

  Future<void> _stopAndTranscribe() async {
    try {
      await _recorder.stop();

      await _recordingSubscription?.cancel();
      _recordingSubscription = null;

      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });

      if (_samples.isEmpty) {
        throw StateError('لم يتم تسجيل أي صوت.');
      }

      await _transcribe(
        Float32List.fromList(_samples),
      );
    } catch (error) {
      if (mounted) {
        _showError('تعذر تحويل التسجيل', error);
      }
    }
  }

  // ==========================================
  // تحويل الصوت إلى نص
  // ==========================================

  Future<void> _transcribe(Float32List samples) async {
    final engine = _engine;

    if (engine == null) return;

    setState(() {
      _isTranscribing = true;
      _transcriptionProgress = 0;
      _error = null;
      _status = 'جاري تحويل الصوت إلى نص على الجهاز...';
    });

    try {
      final task = engine.transcribe(
        samples,
        options: buildExampleTranscribeOptions(
          enableVad: _enableVad,
          vadModelPath: _vadModelPath,
          performanceMode: _performanceMode,
        ),
      );

      _task = task;

      _progressSubscription = task.progress.listen(
        (progress) {
          if (mounted) {
            setState(() {
              _transcriptionProgress = progress;
            });
          }
        },
      );

      final result = await task.result;

      if (!mounted) return;

      final transcript = result.text.trim();

      setState(() {
        _confirmedTranscript = transcript;
        _partialTranscript = '';

        _status = 'انتهى التحويل خلال '
            '${(result.processingTime.inMilliseconds / 1000).toStringAsFixed(1)} ثانية.';
      });

      // تحليل النص واستخراج العملية
      _analyzeTranscript(transcript);
    } catch (error) {
      if (mounted) {
        _showError('فشل تحويل الصوت', error);
      }
    } finally {
      await _progressSubscription?.cancel();

      _progressSubscription = null;
      _task = null;

      if (mounted) {
        setState(() {
          _isTranscribing = false;
        });
      }
    }
  }

  // ==========================================
  // تحليل النص باستخدام محلل وافي
  // ==========================================

  void _analyzeTranscript(String text) {
    if (text.trim().isEmpty) {
      setState(() {
        _parsedOperation = null;
        _saveMessage = 'لم يتم التعرف على كلام واضح.';
      });
      return;
    }

    final operation = WafiParser.parse(text);

    setState(() {
      _parsedOperation = operation;
      _isSaved = false;
      _saveMessage = null;
    });
  }

  // ==========================================
  // حفظ العملية في قاعدة البيانات
  // ==========================================

  Future<void> _saveOperation() async {
    final operation = _parsedOperation;

    if (operation == null ||
        !operation.isClear ||
        _isSaving ||
        _isSaved) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveMessage = null;
    });

    try {
      await WafiDatabase.instance.saveTransaction(
        customerName: operation.customerName!,
        operationType: operation.operationType!,
        amount: operation.amount!,
        description: operation.description,
        originalText: operation.originalText,
      );

      if (!mounted) return;

      setState(() {
        _isSaved = true;
        _saveMessage = 'تم حفظ العملية بنجاح.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _saveMessage = 'تعذر حفظ العملية: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // إلغاء التحويل
  // ==========================================

  void _cancelTranscription() {
    _task?.cancel();

    setState(() {
      _status = 'جاري إلغاء التحويل...';
    });
  }

  // ==========================================
  // التحويل المباشر
  // ==========================================

  Future<void> _startLiveTranscription() async {
    final engine = _engine;

    if (engine == null) return;

    setState(() {
      _isStartingLive = true;
      _confirmedTranscript = '';
      _partialTranscript = '';
      _parsedOperation = null;
      _saveMessage = null;
      _isSaved = false;
      _error = null;
      _status = 'جاري طلب إذن الميكروفون...';
    });

    try {
      final task = await engine.transcribeMicrophone(
        options: buildExampleTranscribeOptions(
          enableVad: _enableVad,
          vadModelPath: _vadModelPath,
        ),
      );

      if (!mounted) {
        await task.cancel();
        engine.dispose();
        return;
      }

      _streamTask = task;

      _streamSubscription = task.updates.listen(
        (update) {
          if (!mounted) return;

          setState(() {
            _confirmedTranscript =
                update.confirmedText.trimLeft();

            _partialTranscript = update.partialText;

            _status = update.isFinal
                ? 'انتهى التحويل المباشر.'
                : 'وافي يستمع ويحّول كلامك...';
          });
        },
        onError: (Object error) {
          if (!mounted) return;

          setState(() {
            _isLiveTranscribing = false;
            _streamTask = null;
          });

          _showError('فشل التحويل المباشر', error);
        },
      );

      setState(() {
        _isStartingLive = false;
        _isLiveTranscribing = true;
        _status = 'جاري الاستماع... سيظهر النص أثناء الكلام.';
      });
    } catch (error) {
      if (!mounted) {
        engine.dispose();
        return;
      }

      setState(() {
        _isStartingLive = false;
      });

      _showError('تعذر بدء الاستماع المباشر', error);
    }
  }

  Future<void> _stopLiveTranscription() async {
    final task = _streamTask;

    if (task == null) return;

    setState(() {
      _status = 'جاري إنهاء التسجيل المباشر...';
    });

    try {
      final complete = await task.stop();

      if (!mounted) return;

      final transcript = complete.confirmedText.trim();

      setState(() {
        _confirmedTranscript = transcript;
        _partialTranscript = '';
        _isLiveTranscribing = false;
        _streamTask = null;
        _status = 'انتهى التسجيل المباشر.';
      });

      // تحليل النص النهائي بعد إيقاف الاستماع
      _analyzeTranscript(transcript);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLiveTranscribing = false;
          _streamTask = null;
        });

        _showError('تعذر إنهاء التسجيل المباشر', error);
      }
    } finally {
      await _streamSubscription?.cancel();
      _streamSubscription = null;
    }
  }

  // ==========================================
  // اختبار الأداء
  // ==========================================

  Future<void> _openBenchmark() async {
    if (_isBusy || _isRecording || _isLiveTranscribing) {
      return;
    }

    _engine?.dispose();

    setState(() {
      _engine = null;
      _status = 'تم فتح اختبار الأداء.';
    });

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BenchmarkPage(),
      ),
    );

    if (mounted) {
      unawaited(_findAndLoadModels());
    }
  }

  // ==========================================
  // عرض الأخطاء
  // ==========================================

  void _showError(String message, Object error) {
    if (!mounted) return;

    setState(() {
      _error = '$message: $error';
      _status = message;
    });
  }

  // ==========================================
  // إغلاق الموارد
  // ==========================================

  @override
  void dispose() {
    final engine = _engine;
    final streamTask = _streamTask;

    _modelManager.close();

    unawaited(_recordingSubscription?.cancel());
    unawaited(_progressSubscription?.cancel());
    unawaited(_streamSubscription?.cancel());

    if (_isRecording) {
      unawaited(_recorder.stop());
    }

    _task?.cancel();

    if (streamTask != null) {
      unawaited(
        streamTask.cancel().whenComplete(
          () => engine?.dispose(),
        ),
      );
    } else if (_isStartingLive) {
      // يتم التخلص من المحرك بعد انتهاء مسار بدء التسجيل.
    } else if (!_isTranscribing) {
      engine?.dispose();
    }

    super.dispose();
  }

  // ==========================================
  // واجهة التسجيل والتحويل
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('وافي - المساعد الصوتي'),
        actions: [
          IconButton(
            onPressed:
                _isBusy || _isRecording || _isLiveTranscribing
                    ? null
                    : _openBenchmark,
            icon: const Icon(Icons.speed),
            tooltip: 'اختبار الأداء',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DiarizationPage(),
                ),
              );
            },
            icon: const Icon(Icons.record_voice_over),
            tooltip: 'تمييز المتحدثين',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'المساعد الصوتي',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'تحدث باللغة العربية وسيحوّل وافي صوتك إلى نص محلياً على الجهاز.',
              style: TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 18),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_status),

                    if (_isDownloading) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _downloadProgress,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _downloadProgress == null
                            ? 'بدء التحميل...'
                            : '${(_downloadProgress! * 100).toStringAsFixed(0)}%',
                      ),
                    ],

                    if (_isLoading) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],

                    if (_isTranscribing) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _transcriptionProgress / 100,
                      ),
                      const SizedBox(height: 8),
                      Text('$_transcriptionProgress%'),
                    ],
                  ],
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_error!),
                ),
              ),
            ],

            const SizedBox(height: 16),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('اكتشاف النشاط الصوتي'),
              subtitle: const Text(
                'تصفية فترات الصمت أثناء التسجيل.',
              ),
              value: _enableVad,
              onChanged:
                  _isBusy || _isRecording || _isLiveTranscribing
                      ? null
                      : (value) {
                          setState(() {
                            _enableVad = value;
                          });
                        },
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<WhisperPerformanceMode>(
              initialValue: _performanceMode,
              decoration: const InputDecoration(
                labelText: 'أداء التحويل',
                border: OutlineInputBorder(),
              ),
              items: WhisperPerformanceMode.values
                  .map(
                    (mode) => DropdownMenuItem(
                      value: mode,
                      child: Text(_performanceModeLabel(mode)),
                    ),
                  )
                  .toList(growable: false),
              onChanged:
                  _isBusy || _isRecording || _isLiveTranscribing
                      ? null
                      : (mode) {
                          if (mode != null) {
                            setState(() {
                              _performanceMode = mode;
                            });
                          }
                        },
            ),

            const SizedBox(height: 16),

            if (!_hasModels)
              FilledButton.icon(
                onPressed:
                    _isBusy ? null : _downloadModels,
                icon: const Icon(Icons.download),
                label: const Text('تحميل النماذج المطلوبة'),
              )
            else if (_engine == null)
              FilledButton.icon(
                onPressed:
                    _isBusy ? null : _findAndLoadModels,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة تشغيل النموذج'),
              )
            else if (_isRecording)
              FilledButton.icon(
                onPressed: _stopAndTranscribe,
                icon: const Icon(Icons.stop),
                label: const Text('إيقاف وتحويل التسجيل'),
              )
            else if (_isLiveTranscribing)
              FilledButton.icon(
                onPressed: _stopLiveTranscription,
                icon: const Icon(Icons.stop_circle),
                label: const Text('إيقاف الاستماع المباشر'),
              )
            else if (_isTranscribing)
              OutlinedButton.icon(
                onPressed: _cancelTranscription,
                icon: const Icon(Icons.cancel),
                label: const Text('إلغاء التحويل'),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed:
                        _isBusy ? null : _startRecording,
                    icon: const Icon(Icons.mic),
                    label: const Text('تسجيل ثم تحويل'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed:
                        _isBusy ? null : _startLiveTranscription,
                    icon: const Icon(Icons.graphic_eq),
                    label: const Text('تحويل مباشر أثناء الكلام'),
                  ),
                ],
              ),

            const SizedBox(height: 25),

            const Text(
              'النص المستخرج من الصوت',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              constraints: const BoxConstraints(
                minHeight: 160,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _confirmedTranscript.isEmpty &&
                      _partialTranscript.isEmpty
                  ? const SelectableText(
                      'سيظهر النص الذي يتعرف عليه وافي هنا.',
                    )
                  : SelectableText.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _confirmedTranscript,
                          ),
                          TextSpan(
                            text: _partialTranscript,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
            ),

            // ==================================
            // تفاصيل العملية المستخرجة
            // ==================================

            if (_parsedOperation != null) ...[
              const SizedBox(height: 20),

              const Text(
                'العملية التي فهمها وافي',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _operationDetail(
                        'اسم العميل',
                        _parsedOperation!.customerName ?? 'غير محدد',
                      ),

                      _operationDetail(
                        'نوع العملية',
                        _parsedOperation!.operationType == 'debt'
                            ? 'دين جديد'
                            : _parsedOperation!.operationType == 'payment'
                                ? 'سداد'
                                : 'غير محدد',
                      ),

                      _operationDetail(
                        'المبلغ',
                        _parsedOperation!.amount == null
                            ? 'غير محدد'
                            : '${_parsedOperation!.amount} ريال',
                      ),

                      _operationDetail(
                        'التفاصيل',
                        _parsedOperation!.description ?? 'لا توجد تفاصيل',
                      ),

                      const SizedBox(height: 12),

                      if (!_parsedOperation!.isClear)
                        Text(
                          _parsedOperation!.message ??
                              'لم أتمكن من فهم العملية بالكامل.',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        FilledButton.icon(
                          onPressed: _isSaving || _isSaved
                              ? null
                              : _saveOperation,
                          icon: Icon(
                            _isSaved ? Icons.check : Icons.save,
                          ),
                          label: Text(
                            _isSaved
                                ? 'تم الحفظ'
                                : _isSaving
                                    ? 'جاري الحفظ...'
                                    : 'حفظ العملية',
                          ),
                        ),

                      if (_saveMessage != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _saveMessage!,
                          style: TextStyle(
                            color: _isSaved
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==========================================
// عرض تفاصيل العملية
// ==========================================

Widget _operationDetail(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

// ==========================================
// أسماء أوضاع الأداء
// ==========================================

String _performanceModeLabel(
  WhisperPerformanceMode mode,
) =>
    switch (mode) {
      WhisperPerformanceMode.responsive => 'سريع الاستجابة',
      WhisperPerformanceMode.balanced => 'متوازن',
      WhisperPerformanceMode.efficient => 'موفر للموارد',
    };
