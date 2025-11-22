class User {
  final String id;
  final String name;
  final String email;
  final double totalSpent;
  final int ticketsBought;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.totalSpent = 0,
    this.ticketsBought = 0,
  });
}
