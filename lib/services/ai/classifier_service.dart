import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

// --- 1. Status enum (otherFish is new) ---
enum ScanStatus {
  ok,
  notFish,
  multipleFish,
  otherFish,
  lowConfidence,
  wrongSpecies,
}

// --- 2. Result class ---
class ClassificationResult {
  final ScanStatus status;
  final String topLabel;

  /// Normal result: the species used for the scan.
  /// wrongSpecies result: the species the model detected instead.
  final String? species;

  /// Only set for a wrongSpecies result: the species the user picked.
  final String? pickedSpecies;

  final bool isFresh;
  final double freshnessConfidence;
  final double speciesConfidence;

  const ClassificationResult({
    required this.status,
    required this.topLabel,
    this.species,
    this.pickedSpecies,
    this.isFresh = false,
    this.freshnessConfidence = 0,
    this.speciesConfidence = 0,
  });

  /// Species is user-selected (SRS FR-08), so replace whatever the model guessed.
  ClassificationResult withSpecies(String selected) => ClassificationResult(
    status: status,
    topLabel: topLabel,
    species: selected,
    isFresh: isFresh,
    freshnessConfidence: freshnessConfidence,
    speciesConfidence: 1.0,
  );

  /// Compares the species the user picked with the model's own guess.
  ///  - Not_Fish / Multiple_Fish / Other_Fish keep their own message.
  ///  - The model is confident it is a different species: wrongSpecies.
  ///  - Otherwise the user's pick is used.
  ClassificationResult checkPickedSpecies(String picked) {
    if (status == ScanStatus.notFish ||
        status == ScanStatus.multipleFish ||
        status == ScanStatus.otherFish) {
      return this;
    }

    final guess = species;
    final different =
        guess != null && guess.toLowerCase() != picked.toLowerCase();

    if (different &&
        speciesConfidence >= ClassifierService.wrongSpeciesThreshold) {
      return ClassificationResult(
        status: ScanStatus.wrongSpecies,
        topLabel: topLabel,
        species: guess,
        pickedSpecies: picked,
        speciesConfidence: speciesConfidence,
      );
    }

    return withSpecies(picked);
  }
}

class ClassifierService {
  static const String _modelAsset = 'assets/models/isdaai_15classes.onnx';
  static const String _labelsAsset = 'assets/models/labels.txt';
  static const int _inputSize = 224;

  /// If Not_Fish + Multiple_Fish + Other_Fish together reach this, the scan
  /// is rejected.
  static const double _rejectThreshold = 0.5;
  static const double _minFreshnessConfidence = 0.6;

  /// How sure the model must be that the fish is a DIFFERENT species than the
  /// one the user picked before we say "This is not <species>".
  static const double wrongSpeciesThreshold = 0.7;

  OrtSession? _session;
  List<String> _labels = [];
  bool _isModelLoaded = false;
  String? _loadError;

  Future<void> loadModel() async {
    try {
      final ort = OnnxRuntime();
      _session = await ort.createSessionFromAsset(_modelAsset);

      final raw = await rootBundle.loadString(_labelsAsset);
      _labels = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      _isModelLoaded = true;
      print("ONNX Model loaded successfully! Classes: $_labels");
    } catch (e) {
      _loadError = e.toString();
      print("Error loading ONNX model: $e");
    }
  }

  bool get isModelLoaded => _isModelLoaded;
  String? get loadError => _loadError;

  // --- For still photos (camera / gallery) ---
  Future<ClassificationResult?> classifyImage(img.Image image) async {
    if (!_isModelLoaded || _session == null) return null;

    OrtValue? inputTensor;
    Map<String, OrtValue>? outputs;

    try {
      final img.Image resized = img.copyResize(
        image,
        width: _inputSize,
        height: _inputSize,
        interpolation: img.Interpolation.linear,
      );

      final inputData = _imageToFloat32List(resized);

      inputTensor = await OrtValue.fromList(inputData.toList(), [
        1,
        _inputSize,
        _inputSize,
        3,
      ]);

      outputs = await _session!.run({'input': inputTensor});

      final outputList = await outputs.values.first.asList();
      final probs = _flattenToDoubles(outputList);

      if (probs.length != _labels.length) {
        print(
          'Output size (${probs.length}) does not match labels (${_labels.length})',
        );
        return null;
      }

      return _interpret(probs);
    } catch (e, st) {
      print("Error during ONNX inference: $e\n$st");
      return null;
    } finally {
      try {
        await inputTensor?.dispose();
        if (outputs != null) {
          for (final v in outputs.values) {
            await v.dispose();
          }
        }
      } catch (_) {}
    }
  }

  /// Flattens nested lists (List / Float32List / num) into a flat List<double>.
  List<double> _flattenToDoubles(dynamic data) {
    final result = <double>[];
    void walk(dynamic item) {
      if (item is num) {
        result.add(item.toDouble());
      } else if (item is Iterable) {
        for (final e in item) {
          walk(e);
        }
      }
    }

    walk(data);
    return result;
  }

  Float32List _imageToFloat32List(img.Image image) {
    final Float32List float32List = Float32List(
      1 * _inputSize * _inputSize * 3,
    );
    int index = 0;
    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = image.getPixel(x, y);
        // The model was trained with raw 0-255 pixels (Rescaling layer inside)
        float32List[index++] = pixel.r.toDouble();
        float32List[index++] = pixel.g.toDouble();
        float32List[index++] = pixel.b.toDouble();
      }
    }
    return float32List;
  }

  ClassificationResult _interpret(List<double> probs) {
    double notFish = 0;
    double multiple = 0;
    double other = 0;
    double pFresh = 0;
    double pStale = 0;
    int topIndex = 0;
    final Map<String, double> speciesProb = {};

    for (var i = 0; i < probs.length; i++) {
      final p = probs[i];
      if (p > probs[topIndex]) topIndex = i;

      final name = _labels[i];
      if (name == 'Not_Fish') {
        notFish = p;
        continue;
      }
      if (name == 'Multiple_Fish') {
        multiple = p;
        continue;
      }
      if (name == 'Other_Fish') {
        other = p;
        continue;
      }

      final cut = name.lastIndexOf('_');
      final sp = cut == -1 ? name : name.substring(0, cut);
      speciesProb[sp] = (speciesProb[sp] ?? 0) + p;

      if (name.endsWith('_Fresh')) {
        pFresh += p;
      } else if (name.endsWith('_Stale')) {
        pStale += p;
      }
    }

    final topLabel = _labels[topIndex];

    // 1) Reject classes first
    if (notFish + multiple + other >= _rejectThreshold) {
      final ScanStatus s;
      if (other >= notFish && other >= multiple) {
        s = ScanStatus.otherFish;
      } else if (multiple > notFish) {
        s = ScanStatus.multipleFish;
      } else {
        s = ScanStatus.notFish;
      }
      return ClassificationResult(status: s, topLabel: topLabel);
    }

    // 2) Best species (the camera screen compares this with the user's pick)
    String? bestSpecies;
    double bestSpeciesProb = 0;
    speciesProb.forEach((name, p) {
      if (p > bestSpeciesProb) {
        bestSpecies = name;
        bestSpeciesProb = p;
      }
    });

    // 3) Fresh vs Stale
    final fishTotal = pFresh + pStale;
    final isFresh = pFresh >= pStale;
    final freshConf = fishTotal == 0
        ? 0.0
        : (isFresh ? pFresh : pStale) / fishTotal;

    return ClassificationResult(
      status: freshConf < _minFreshnessConfidence
          ? ScanStatus.lowConfidence
          : ScanStatus.ok,
      topLabel: topLabel,
      species: bestSpecies,
      isFresh: isFresh,
      freshnessConfidence: freshConf,
      speciesConfidence: bestSpeciesProb,
    );
  }

  void dispose() {
    _session = null;
  }
}
