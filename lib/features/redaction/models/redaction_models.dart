import 'redaction_coordinates.dart';

export 'redaction_coordinates.dart';

enum DetectionKind {
  face,
  code,
  email,
  phone,
  postalCode,
  card,
  coordinate,
  labelledText,
  allText,
  statusRegion,
}

enum Certainty { automatic, review }

class DetectionRegion {
  DetectionRegion({
    required this.id,
    required this.kind,
    required this.normalizedRect,
    this.confidence = 1,
    this.certainty = Certainty.automatic,
    this.reason = '',
    this.sourceDetector = 'local',
    this.isEnabled = true,
  });
  final String id;
  final DetectionKind kind;
  final NormalizedRect normalizedRect;
  final double confidence;
  final Certainty certainty;
  final String reason;
  final String sourceDetector;
  bool isEnabled;
}

class RecognizedTextRegion {
  const RecognizedTextRegion({
    required this.text,
    required this.normalizedRect,
    this.confidence = 1,
  });
  final String text;
  final NormalizedRect normalizedRect;
  final double confidence;
}

class Stamp {
  const Stamp({
    required this.id,
    required this.rect,
    this.kind = 'black',
    this.isAutomatic = false,
  });
  final String id;
  final NormalizedRect rect;
  final String kind;
  final bool isAutomatic;

  Stamp copyWith({NormalizedRect? rect, String? kind}) => Stamp(
    id: id,
    rect: rect ?? this.rect,
    kind: kind ?? this.kind,
    isAutomatic: isAutomatic,
  );
}

enum DetectionOutcome { empty, success, exception, unsupported }

class TextDetectionResult {
  const TextDetectionResult({
    this.regions = const [],
    required this.outcome,
    this.error,
  });

  factory TextDetectionResult.fromRegions(List<RecognizedTextRegion> regions) =>
      TextDetectionResult(
        regions: List.unmodifiable(regions),
        outcome: regions.isEmpty
            ? DetectionOutcome.empty
            : DetectionOutcome.success,
      );

  factory TextDetectionResult.empty() =>
      const TextDetectionResult(outcome: DetectionOutcome.empty);

  factory TextDetectionResult.unsupported() =>
      const TextDetectionResult(outcome: DetectionOutcome.unsupported);

  factory TextDetectionResult.exception({String? error}) =>
      TextDetectionResult(outcome: DetectionOutcome.exception, error: error);

  final List<RecognizedTextRegion> regions;
  final DetectionOutcome outcome;
  final String? error;

  bool get isException => outcome == DetectionOutcome.exception;
  bool get isUnsupported => outcome == DetectionOutcome.unsupported;
  bool get isSuccess => outcome == DetectionOutcome.success;
}

class DetectionResult {
  DetectionResult({
    this.regions = const [],
    this.outcome = DetectionOutcome.empty,
    this.error,
    this.width,
    this.height,
    this.faceCount,
  });

  factory DetectionResult.exception({String? error, dynamic stackTrace}) =>
      DetectionResult(outcome: DetectionOutcome.exception, error: error);

  factory DetectionResult.empty() =>
      DetectionResult(outcome: DetectionOutcome.empty);

  final List<DetectionRegion> regions;
  final DetectionOutcome outcome;
  final String? error;
  final int? width;
  final int? height;
  final int? faceCount;

  bool get isEmpty => regions.isEmpty;
  bool get isSuccess => outcome == DetectionOutcome.success;
  bool get isException => outcome == DetectionOutcome.exception;
}

abstract interface class FaceRegionDetector {
  Future<DetectionResult> detect(Uint8ListImageInput input);
}

abstract interface class TextRegionDetector {
  Future<TextDetectionResult> detect(Uint8ListImageInput input);
}

abstract interface class CodeRegionDetector {
  Future<List<DetectionRegion>> detect(Uint8ListImageInput input);
}

class Uint8ListImageInput {
  const Uint8ListImageInput(this.bytes, {this.mimeType});
  final List<int> bytes;
  final String? mimeType;
}
