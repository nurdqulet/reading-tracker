/// Where the user is with a book. Sent to the server by [wire] name.
enum ReadingStatus {
  wantToRead('want_to_read', 'Want to read'),
  reading('reading', 'Reading'),
  read('read', 'Read');

  const ReadingStatus(this.wire, this.label);

  final String wire;
  final String label;

  static ReadingStatus fromWire(String s) => values.firstWhere(
    (v) => v.wire == s,
    orElse: () => throw FormatException('status: unknown "$s"'),
  );
}
