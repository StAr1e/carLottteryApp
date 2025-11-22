class Ticket {
  final String id;
  final String carName;
  final int ticketNumber;
  final double price;
  final DateTime purchasedAt;
  final String carImage;

  Ticket({
    required this.id,
    required this.carName,
    required this.ticketNumber,
    required this.price,
    required this.purchasedAt,
    required this.carImage,
  });
}

class GroupedTicket {
  final String carName;
  final String carImage;
  final int count;
  final double totalPrice;
  final DateTime lastPurchasedAt;
  final List<int> ticketNumbers;

  GroupedTicket({
    required this.carName,
    required this.carImage,
    required this.count,
    required this.totalPrice,
    required this.lastPurchasedAt,
    required this.ticketNumbers,
  });
}
