enum SeatCategory {
  general,
  women,
  accessible,
}

enum SeatStatus {
  free,
  occupied,
}

class Seat {
  final int number;
  final int row; // 1 to 7 or 8
  final int column; // 0, 1 (left of aisle), 2, 3 (right of aisle)
  final SeatCategory category;
  SeatStatus status;

  Seat({
    required this.number,
    required this.row,
    required this.column,
    required this.category,
    this.status = SeatStatus.free,
  });

  bool get isOccupied => status == SeatStatus.occupied;
  bool get isFree => status == SeatStatus.free;

  Seat copyWith({
    int? number,
    int? row,
    int? column,
    SeatCategory? category,
    SeatStatus? status,
  }) {
    return Seat(
      number: number ?? this.number,
      row: row ?? this.row,
      column: column ?? this.column,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }
}
