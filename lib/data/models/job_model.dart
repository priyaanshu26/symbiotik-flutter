import 'package:flutter/foundation.dart';

/// Strongly-typed representation of a job listing from the Arbeitnow API.
///
/// No `dynamic` or `Map<String, dynamic>` leaks beyond this boundary.
@immutable
class JobModel {
  const JobModel({
    required this.slug,
    required this.title,
    required this.companyName,
    required this.location,
    required this.description,
    required this.url,
    required this.remote,
    required this.tags,
    required this.jobTypes,
    required this.createdAt,
  });

  final String slug;
  final String title;
  final String companyName;
  final String location;
  final String description;
  final String url;
  final bool remote;
  final List<String> tags;
  final List<String> jobTypes;
  final int createdAt;

  // ── Deserialization ────────────────────────────────────────────────────────

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled',
      companyName: json['company_name'] as String? ?? 'Unknown Company',
      location: json['location'] as String? ?? 'Remote',
      description: json['description'] as String? ?? '',
      url: json['url'] as String? ?? '',
      remote: json['remote'] as bool? ?? false,
      tags: _parseStringList(json['tags']),
      jobTypes: _parseStringList(json['job_types']),
      createdAt: json['created_at'] as int? ?? 0,
    );
  }

  // ── Serialization ──────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'title': title,
        'company_name': companyName,
        'location': location,
        'description': description,
        'url': url,
        'remote': remote,
        'tags': tags,
        'job_types': jobTypes,
        'created_at': createdAt,
      };

  // ── Helpers ────────────────────────────────────────────────────────────────

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }

  /// Returns a formatted date string from the Unix [createdAt] timestamp.
  DateTime get postedDate =>
      DateTime.fromMillisecondsSinceEpoch(createdAt * 1000);

  JobModel copyWith({
    String? slug,
    String? title,
    String? companyName,
    String? location,
    String? description,
    String? url,
    bool? remote,
    List<String>? tags,
    List<String>? jobTypes,
    int? createdAt,
  }) {
    return JobModel(
      slug: slug ?? this.slug,
      title: title ?? this.title,
      companyName: companyName ?? this.companyName,
      location: location ?? this.location,
      description: description ?? this.description,
      url: url ?? this.url,
      remote: remote ?? this.remote,
      tags: tags ?? this.tags,
      jobTypes: jobTypes ?? this.jobTypes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobModel &&
          runtimeType == other.runtimeType &&
          slug == other.slug;

  @override
  int get hashCode => slug.hashCode;

  @override
  String toString() => 'JobModel(slug: $slug, title: $title)';
}
