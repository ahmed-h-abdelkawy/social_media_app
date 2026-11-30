/// Helper function for ['counts']
int readEmbeddedCount(Object? relation) {
  if (relation is List && relation.isNotEmpty) {
    final first = relation.first;
    if (first is Map<String, dynamic>) {
      return (first['count'] as num?)?.toInt() ?? 0;
    }
  }
  return 0;
}
