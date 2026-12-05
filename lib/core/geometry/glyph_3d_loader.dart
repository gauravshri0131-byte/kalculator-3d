import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../services/platform_env_stub.dart'
    if (dart.library.io) '../services/platform_env_io.dart';

class Vector3 {
  final double x;
  final double y;
  final double z;

  const Vector3(this.x, this.y, this.z);

  double dot(Vector3 other) => x * other.x + y * other.y + z * other.z;

  Vector3 normalized() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len < 0.0001) return const Vector3(0, 0, 1);
    return Vector3(x / len, y / len, z / len);
  }
}

class Glyph3DFace {
  final List<int> indices;
  final Vector3 normal;

  const Glyph3DFace({required this.indices, required this.normal});

  factory Glyph3DFace.fromJson(Map<String, dynamic> json) {
    final normList = (json['normal'] as List).cast<num>();
    return Glyph3DFace(
      indices: (json['indices'] as List).cast<int>(),
      normal: Vector3(normList[0].toDouble(), normList[1].toDouble(), normList[2].toDouble()),
    );
  }
}

class Glyph3DMesh {
  final double advance;
  final double width;
  final double height;
  final double minY;
  final double maxY;
  final double depth;
  final List<Vector3> vertices;
  final List<Glyph3DFace> frontCapFaces;
  final List<Glyph3DFace> frontBevelFaces;
  final List<Glyph3DFace> sideFaces;

  const Glyph3DMesh({
    required this.advance,
    required this.width,
    required this.height,
    required this.minY,
    required this.maxY,
    required this.depth,
    required this.vertices,
    required this.frontCapFaces,
    required this.frontBevelFaces,
    required this.sideFaces,
  });

  factory Glyph3DMesh.fromJson(Map<String, dynamic> json) {
    final rawVerts = (json['vertices'] as List);
    final verts = rawVerts.map((v) {
      final list = (v as List).cast<num>();
      return Vector3(list[0].toDouble(), list[1].toDouble(), list[2].toDouble());
    }).toList();

    return Glyph3DMesh(
      advance: (json['advance'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      minY: (json['min_y'] as num).toDouble(),
      maxY: (json['max_y'] as num).toDouble(),
      depth: (json['depth'] as num).toDouble(),
      vertices: verts,
      frontCapFaces: ((json['front_cap_faces'] as List?) ?? [])
          .map((f) => Glyph3DFace.fromJson(f as Map<String, dynamic>))
          .toList(),
      frontBevelFaces: ((json['front_bevel_faces'] as List?) ?? [])
          .map((f) => Glyph3DFace.fromJson(f as Map<String, dynamic>))
          .toList(),
      sideFaces: ((json['side_faces'] as List?) ?? [])
          .map((f) => Glyph3DFace.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Glyph3DLoader {
  static final Map<String, Glyph3DMesh> _cache = {};
  static bool _isLoaded = false;

  static bool get isLoaded => _isLoaded;

  static Future<void> init() async {
    if (_isLoaded) return;

    String? jsonContent;

    // 1. Try loading from asset bundle
    try {
      jsonContent = await rootBundle.loadString('assets/geometry/glyph_3d_meshes.json');
    } catch (_) {}

    // 2. Fallback to direct file loading for tests or local execution
    jsonContent ??= tryReadLocalFileSync([
      'K:/assets/geometry/glyph_3d_meshes.json',
      'assets/geometry/glyph_3d_meshes.json',
    ]);

    if (jsonContent != null) {
      final Map<String, dynamic> decoded = jsonDecode(jsonContent);
      decoded.forEach((key, value) {
        _cache[key] = Glyph3DMesh.fromJson(value as Map<String, dynamic>);
      });
      _isLoaded = true;
    }
  }

  static Glyph3DMesh? get(String char) {
    if (!_isLoaded) {
      // Synchronous attempt for immediate test execution
      final localJson = tryReadLocalFileSync([
        'K:/assets/geometry/glyph_3d_meshes.json',
        'assets/geometry/glyph_3d_meshes.json',
      ]);
      if (localJson != null) {
        final decoded = jsonDecode(localJson) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _cache[key] = Glyph3DMesh.fromJson(value as Map<String, dynamic>);
        });
        _isLoaded = true;
      }
    }
    return _cache[char];
  }

  static bool has(String char) => _cache.containsKey(char);
}
