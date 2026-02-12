enum WorkStatus { todo, inProgress, done }

extension WorkStatusX on WorkStatus {
  String get apiValue {
    switch (this) {
      case WorkStatus.todo:
        return 'todo';
      case WorkStatus.inProgress:
        return 'in_progress';
      case WorkStatus.done:
        return 'done';
    }
  }

  String get label {
    switch (this) {
      case WorkStatus.todo:
        return 'Todo';
      case WorkStatus.inProgress:
        return 'In Progress';
      case WorkStatus.done:
        return 'Done';
    }
  }

  static WorkStatus fromApi(String value) {
    switch (value) {
      case 'todo':
        return WorkStatus.todo;
      case 'in_progress':
        return WorkStatus.inProgress;
      case 'done':
        return WorkStatus.done;
      default:
        return WorkStatus.todo;
    }
  }
}

// ===== Helpers: parse int from dynamic (int/num/String) =====

int? _toIntNullable(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

int _toInt(dynamic v, {int fallback = 0}) {
  return _toIntNullable(v) ?? fallback;
}

// ==========================================================

class Work {
  final int? id;
  final int level;
  final String worktype;
  final WorkStatus status;

  const Work({
    this.id,
    required this.level,
    required this.worktype,
    required this.status,
  });

  Work copyWith({
    int? id,
    int? level,
    String? worktype,
    WorkStatus? status,
  }) {
    return Work(
      id: id ?? this.id,
      level: level ?? this.level,
      worktype: worktype ?? this.worktype,
      status: status ?? this.status,
    );
  }

  factory Work.fromJson(Map<String, dynamic> json) {
    return Work(
      // id có thể là 1 hoặc "1"
      id: _toIntNullable(json['id']),

      // level có thể là 1 hoặc "1"
      level: _toInt(json['level']),

      // đảm bảo luôn là String
      worktype: (json['worktype'] ?? '').toString(),

      // đảm bảo luôn là String
      status: WorkStatusX.fromApi((json['status'] ?? 'todo').toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'level': level,
      'worktype': worktype,
      'status': status.apiValue,
    };
  }
}