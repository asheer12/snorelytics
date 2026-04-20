import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class SnoreDataPoint {
  final double time;
  final double amplitude;
  final bool isSnore;

  SnoreDataPoint(this.time, this.amplitude, this.isSnore);
}

class AudioService {
  final AudioRecorder recorder = AudioRecorder();

  final List<SnoreDataPoint> dataPoints = [];
  final List<double> _buffer = [];

  StreamSubscription<Uint8List>? _subscription;

  late Interpreter cnnModel;

  int snoreCount = 0;
  double _time = 0;
  bool _snoreOngoing = false;

  static const int sampleRate = 16000;
  static const int windowSize = 32000; // 2 sec
  static const int nMels = 64;
  static const int hopLength = 512;

  // =========================
  // INIT MODEL
  // =========================
  Future<void> init() async {
    cnnModel = await Interpreter.fromAsset('assets/snore_cnn_model.tflite');
    print("✅ CNN Loaded");
  }

  // =========================
  // START STREAM
  // =========================
  Future<void> start(Function(List<SnoreDataPoint>) onUpdate) async {
    await init();

    if (!await Permission.microphone.request().isGranted) {
      print("❌ Microphone permission denied");
      return;
    }

    final stream = await recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
    );

    _subscription = stream.listen((chunk) {
      final samples = _pcmToFloat(chunk);
      _buffer.addAll(samples);

      while (_buffer.length >= windowSize) {
        final window = _buffer.sublist(0, windowSize);
        _buffer.removeRange(0, windowSize);

        _process(window, onUpdate);
      }
    });
  }

  // =========================
  // PROCESS WINDOW
  // =========================
  void _process(List<double> chunk, Function(List<SnoreDataPoint>) onUpdate) {
    final amp = _rms(chunk);
    final energy = _energy(chunk);
    final zcr = _zcr(chunk);

    final rf = _ruleBased(amp, energy, zcr);
    final cnn = _predictCNN(chunk);

    final isSnore = rf || cnn;

    if (isSnore && !_snoreOngoing) {
      snoreCount++;
      _snoreOngoing = true;
      print("😴 SNORE DETECTED | count=$snoreCount");
    } else if (!isSnore) {
      _snoreOngoing = false;
    }

    _time += windowSize / sampleRate;

    dataPoints.add(SnoreDataPoint(_time, amp, isSnore));

    onUpdate(List.from(dataPoints));

    print("AMP:$amp | ENERGY:$energy | ZCR:$zcr | RF:$rf | CNN:$cnn");
  }

  // =========================
  // STOP
  // =========================
  Future<void> stop() async {
    await _subscription?.cancel();
    await recorder.stop();

    _buffer.clear();
    dataPoints.clear();
    snoreCount = 0;
    _time = 0;
    _snoreOngoing = false;
  }

  // =========================
  // PCM CONVERSION
  // =========================
  List<double> _pcmToFloat(Uint8List data) {
    final samples = <double>[];

    for (int i = 0; i < data.length - 1; i += 2) {
      int value = data[i] | (data[i + 1] << 8);
      if (value >= 32768) value -= 65536;
      samples.add(value / 32768.0);
    }

    return samples;
  }

  // =========================
  // FEATURES
  // =========================
  double _rms(List<double> x) {
    double sum = 0;
    for (final v in x) {
      sum += v * v;
    }
    return sqrt(sum / x.length);
  }

  double _energy(List<double> x) {
    double sum = 0;
    for (final v in x) {
      sum += v * v;
    }
    return sum;
  }

  double _zcr(List<double> x) {
    int count = 0;
    for (int i = 1; i < x.length; i++) {
      if ((x[i] > 0 && x[i - 1] < 0) || (x[i] < 0 && x[i - 1] > 0)) {
        count++;
      }
    }
    return count.toDouble();
  }

  // =========================
  // RULE MODEL (STABLE)
  // =========================
  bool _ruleBased(double amp, double energy, double zcr) {
    return amp > 0.02 && zcr < 7000 && energy > 0.2;
  }

  // =========================
  // CNN PREDICTION (FIXED FOR PYTHON MODEL)
  // =========================
  bool _predictCNN(List<double> audio) {
    try {
      final spec = _melLikeSpectrogram(audio);

      final mean = spec.reduce((a, b) => a + b) / spec.length;

      final std = sqrt(
        spec.map((e) => pow(e - mean, 2)).reduce((a, b) => a + b) / spec.length,
      );

      final normalized = spec.map((e) => (e - mean) / (std + 1e-8)).toList();

      // ✅ FIXED SHAPE: [1, 64, 64, 1]
      final input = [
        List.generate(
          nMels,
          (i) => List.generate(nMels, (j) => [normalized[i * nMels + j]]),
        ),
      ];

      final output = List.generate(1, (_) => [0.0]);

      cnnModel.run(input, output);

      return output[0][0] > 0.5;
    } catch (e) {
      print("❌ CNN error: $e");
      return false;
    }
  }

  // =========================
  // PYTHON-LIKE MEL APPROX (MATCHES YOUR TRAINING LOGIC)
  // =========================
  List<double> _melLikeSpectrogram(List<double> audio) {
    final int frameSize = hopLength;
    final int size = nMels * nMels;

    final result = List<double>.filled(size, 0);

    for (int i = 0; i < nMels; i++) {
      for (int j = 0; j < nMels; j++) {
        int start = (i * hopLength + j * hopLength) % audio.length;

        double energy = 0;

        for (int k = 0; k < frameSize && start + k < audio.length; k++) {
          final v = audio[start + k];
          energy += v * v;
        }

        result[i * nMels + j] = log(energy + 1e-8);
      }
    }

    return result;
  }
}

// import 'dart:async';
// import 'dart:math';
// import 'dart:typed_data';
// import 'package:record/record.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';

// class SnoreDataPoint {
//   final double time;
//   final double amplitude;
//   final bool isSnore;

//   SnoreDataPoint(this.time, this.amplitude, this.isSnore);
// }

// class AudioService {
//   final AudioRecorder recorder = AudioRecorder();

//   final List<SnoreDataPoint> dataPoints = [];
//   final List<double> _buffer = [];

//   StreamSubscription<Uint8List>? _subscription;

//   late Interpreter cnnModel;

//   int snoreCount = 0;
//   double _time = 0;
//   bool _snoreOngoing = false;

//   static const int sampleRate = 16000;
//   static const int windowSize = 32000; // 2 sec
//   static const int nMels = 64;

//   // =========================
//   // INIT MODEL
//   // =========================
//   Future<void> init() async {
//     cnnModel = await Interpreter.fromAsset('assets/snore_cnn_model_2.tflite');

//     print("✅ CNN Model Loaded: ${cnnModel.address}");
//   }

//   // =========================
//   // START STREAM
//   // =========================
//   Future<void> start(Function(List<SnoreDataPoint>) onUpdate) async {
//     await init();

//     if (!await Permission.microphone.request().isGranted) {
//       print("❌ Microphone permission denied");
//       return;
//     }

//     final stream = await recorder.startStream(
//       const RecordConfig(
//         encoder: AudioEncoder.pcm16bits,
//         sampleRate: sampleRate,
//         numChannels: 1,
//       ),
//     );

//     _subscription = stream.listen((chunk) {
//       final samples = _pcmToFloat(chunk);
//       _buffer.addAll(samples);

//       while (_buffer.length >= windowSize) {
//         final window = _buffer.sublist(0, windowSize);
//         _buffer.removeRange(0, windowSize);

//         _process(window, onUpdate);
//       }
//     });
//   }

//   // =========================
//   // PROCESS AUDIO WINDOW
//   // =========================
//   void _process(List<double> chunk, Function(List<SnoreDataPoint>) onUpdate) {
//     final amp = _rms(chunk);
//     final energy = _energy(chunk);
//     final zcr = _zcr(chunk);

//     final rf = _ruleBased(amp, energy, zcr);
//     final cnn = _predictCNN(chunk);

//     final isSnore = rf || cnn;

//     if (isSnore && !_snoreOngoing) {
//       snoreCount++;
//       _snoreOngoing = true;
//       print("😴 SNORE DETECTED | count=$snoreCount");
//     } else if (!isSnore) {
//       _snoreOngoing = false;
//     }

//     _time += windowSize / sampleRate;

//     dataPoints.add(SnoreDataPoint(_time, amp, isSnore));

//     onUpdate(List.from(dataPoints));

//     print("AMP:$amp | ENERGY:$energy | ZCR:$zcr | RF:$rf | CNN:$cnn");
//   }

//   // =========================
//   // STOP
//   // =========================
//   Future<void> stop() async {
//     await _subscription?.cancel();
//     await recorder.stop();

//     _buffer.clear();
//     dataPoints.clear();
//     snoreCount = 0;
//     _time = 0;
//     _snoreOngoing = false;
//   }

//   // =========================
//   // PCM -> Float
//   // =========================
//   List<double> _pcmToFloat(Uint8List data) {
//     final samples = <double>[];

//     for (int i = 0; i < data.length - 1; i += 2) {
//       int value = data[i] | (data[i + 1] << 8);

//       if (value >= 32768) value -= 65536;

//       samples.add(value / 32768.0);
//     }

//     return samples;
//   }

//   // =========================
//   // FEATURES
//   // =========================
//   double _rms(List<double> x) {
//     double sum = 0;
//     for (final v in x) {
//       sum += v * v;
//     }
//     return sqrt(sum / x.length);
//   }

//   double _energy(List<double> x) {
//     double sum = 0;
//     for (final v in x) {
//       sum += v * v;
//     }
//     return sum;
//   }

//   double _zcr(List<double> x) {
//     int count = 0;

//     for (int i = 1; i < x.length; i++) {
//       if ((x[i] > 0 && x[i - 1] < 0) || (x[i] < 0 && x[i - 1] > 0)) {
//         count++;
//       }
//     }

//     return count.toDouble();
//   }

//   // =========================
//   // RULE MODEL (FIXED)
//   // =========================
//   bool _ruleBased(double amp, double energy, double zcr) {
//     return amp > 0.015 && zcr < 6000 && energy > 0.3;
//   }

//   // =========================
//   // CNN PREDICTION (FIXED SHAPE)
//   // =========================
//   bool _predictCNN(List<double> audio) {
//     try {
//       final spec = _fakeMel(audio);

//       final mean = spec.reduce((a, b) => a + b) / spec.length;

//       final std = sqrt(
//         spec.map((e) => pow(e - mean, 2)).reduce((a, b) => a + b) / spec.length,
//       );

//       final norm = spec.map((e) => (e - mean) / (std + 1e-8)).toList();

//       // ✅ FIXED SHAPE: [1, 64, 64, 1]
//       final input = [
//         List.generate(
//           nMels,
//           (i) => List.generate(nMels, (j) => [norm[i * nMels + j]]),
//         ),
//       ];

//       final output = List.generate(1, (_) => [0.0]);

//       cnnModel.run(input, output);

//       final score = output[0][0];

//       return score > 0.5;
//     } catch (e) {
//       print("❌ CNN error: $e");
//       return false;
//     }
//   }

//   // =========================
//   // SIMPLE SPECTROGRAM (STABLE)
//   // =========================
//   List<double> _fakeMel(List<double> audio) {
//     final hop = (audio.length / (nMels * nMels)).floor().clamp(1, audio.length);

//     final out = List<double>.filled(nMels * nMels, 0);

//     for (int i = 0; i < nMels; i++) {
//       for (int j = 0; j < nMels; j++) {
//         final start = (i * nMels + j) * hop;

//         double sum = 0;

//         for (int k = 0; k < hop && start + k < audio.length; k++) {
//           final v = audio[start + k];
//           sum += v * v;
//         }

//         out[i * nMels + j] = log(sum + 1e-8);
//       }
//     }

//     return out;
//   }
// }
