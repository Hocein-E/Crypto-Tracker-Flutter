class GraphPoint {
  DateTime? date;
  double? price;

  GraphPoint({this.date, this.price});

  factory GraphPoint.fromJSON(Map<String, dynamic> map) {
    return GraphPoint(
      date: DateTime.fromMillisecondsSinceEpoch(map['time']),
      price: double.tryParse(map['priceUsd'].toString()) ?? 0.0,
    );
  }

  // Keeping this for compatibility if needed, but updating it to handle Map
  GraphPoint.fromList(dynamic data) {
    if (data is Map) {
      date = DateTime.fromMillisecondsSinceEpoch(data['time']);
      price = double.tryParse(data['priceUsd'].toString()) ?? 0.0;
    } else if (data is List) {
      date = DateTime.fromMillisecondsSinceEpoch(data[0]);
      price = data[1].toDouble();
    }
  }
}
