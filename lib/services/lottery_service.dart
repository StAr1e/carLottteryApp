import 'package:flutter/material.dart';
import 'dart:math';
import '../models/car.dart';
import '../models/user.dart';
import '../models/ticket.dart';
import '../models/winner.dart';

class LotteryService extends ChangeNotifier {
  static final LotteryService _instance = LotteryService._internal();
  factory LotteryService() => _instance;

  late User _currentUser;
  final List<Ticket> _userTickets = [];
  final List<Car> _cars = [
    Car(
      id: '1',
      name: 'Rolls-Royce Spectre',
      imageUrl: 'https://images.unsplash.com/photo-1631295868223-63265b40d9e4?auto=format&fit=crop&w=800&q=80',
      price: 5000,
      ticketsLeft: 1000,
      totalTickets: 1000,
      year: '2023',
      specs: 'Electric • 577 HP',
    ),
    Car(
      id: '2',
      name: 'Ferrari SF90 Stradale',
      imageUrl: 'https://images.unsplash.com/photo-1592198084033-aade902d1aae?auto=format&fit=crop&w=800&q=80',
      price: 5000,
      ticketsLeft: 1000,
      totalTickets: 1000,
      year: '2022',
      specs: 'Hybrid • 986 HP',
    ),
    Car(
      id: '3',
      name: 'Lamborghini Aventador SVJ',
      imageUrl: 'https://images.unsplash.com/photo-1582471077830-b31208b23f87?auto=format&fit=crop&w=800&q=80',
      price: 70000,
      ticketsLeft: 5,
      totalTickets: 10,
      year: '2021',
      specs: 'V12 • 759 HP',
    ),
  ];

  List<Car> _filteredCars = [];
  String _searchQuery = '';
  final List<Winner> _winners = [];

  List<Car> get cars => _searchQuery.isEmpty ? _cars : _filteredCars;
  User get currentUser => _currentUser;
  List<Ticket> get userTickets => _userTickets;
  String get searchQuery => _searchQuery;
  List<Winner> get winners => _winners;

  List<GroupedTicket> get groupedTickets {
    final Map<String, List<Ticket>> ticketsByCarMap = {};

    for (var ticket in _userTickets) {
      if (!ticketsByCarMap.containsKey(ticket.carName)) {
        ticketsByCarMap[ticket.carName] = [];
      }
      ticketsByCarMap[ticket.carName]!.add(ticket);
    }

    return ticketsByCarMap.entries.map((entry) {
      final tickets = entry.value;
      final totalPrice = tickets.fold<double>(0, (sum, ticket) => sum + ticket.price);
      final lastPurchased = tickets.map((t) => t.purchasedAt).reduce((a, b) => a.isAfter(b) ? a : b);
      final ticketNumbers = tickets.map((t) => t.ticketNumber).toList();

      return GroupedTicket(
        carName: entry.key,
        carImage: tickets.first.carImage,
        count: tickets.length,
        totalPrice: totalPrice,
        lastPurchasedAt: lastPurchased,
        ticketNumbers: ticketNumbers,
      );
    }).toList();
  }

  LotteryService._internal() {
    _currentUser = User(
      id: '1',
      name: 'User1',
      email: 'emailaddress@gmail.com',
      totalSpent: 0,
      ticketsBought: 0,
    );
  }

  void addCar(Car car) {
    _cars.insert(0, car);
    notifyListeners();
  }

  void buyTicket(Car car, int quantity) {
    final carIndex = _cars.indexWhere((c) => c.id == car.id);
    if (carIndex != -1) {
      final updatedCar = Car(
        id: car.id,
        name: car.name,
        imageUrl: car.imageUrl,
        price: car.price,
        ticketsLeft: car.ticketsLeft - quantity,
        totalTickets: car.totalTickets,
        year: car.year,
        specs: car.specs,
      );
      _cars[carIndex] = updatedCar;
    }

    for (int i = 0; i < quantity; i++) {
      final ticketNumber = 10000 + _userTickets.length + i;
      final ticket = Ticket(
        id: '${DateTime.now().millisecondsSinceEpoch}_$i',
        carName: car.name,
        ticketNumber: ticketNumber,
        price: car.price.toDouble(),
        purchasedAt: DateTime.now(),
        carImage: car.imageUrl,
      );
      _userTickets.add(ticket);
    }

    _currentUser = User(
      id: _currentUser.id,
      name: _currentUser.name,
      email: _currentUser.email,
      totalSpent: _currentUser.totalSpent + (car.price * quantity),
      ticketsBought: _currentUser.ticketsBought + quantity,
    );

    notifyListeners();
  }

  void searchCars(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredCars = [];
    } else {
      _filteredCars = _cars.where((car) {
        return car.name.toLowerCase().contains(query.toLowerCase()) ||
               car.specs.toLowerCase().contains(query.toLowerCase()) ||
               car.year.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  void updateUser(String name, String email) {
    _currentUser = User(
      id: _currentUser.id,
      name: name,
      email: email,
      totalSpent: _currentUser.totalSpent,
      ticketsBought: _currentUser.ticketsBought,
    );
    notifyListeners();
  }

  void generateRandomWinner(Car car) {
    final random = Random();
    final availableTicketNumbers = List<int>.generate(car.totalTickets - (car.totalTickets - car.ticketsLeft), (index) => 10000 + index);
    
    if (availableTicketNumbers.isEmpty) return;

    final winnerTicketNumber = availableTicketNumbers[random.nextInt(availableTicketNumbers.length)];
    
    final names = [
      'Muhammad Ali', 'Sara Ahmed', 'Hassan Khan', 'Fatima Noor',
      'Omar Farooq', 'Aisha Malik', 'Zain Abbas', 'Maryam Sheikh',
      'Abdullah Raza', 'Hira Khalid', 'Bilal Ahmed', 'Zara Khan'
    ];

    final randomName = names[random.nextInt(names.length)];

    final winner = Winner(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: randomName,
      car: car.name,
      date: DateTime.now(),
      ticketNumber: '#$winnerTicketNumber',
      carImage: car.imageUrl,
    );

    _winners.insert(0, winner);
    
    final carIndex = _cars.indexWhere((c) => c.id == car.id);
    if (carIndex != -1) {
      final updatedCar = Car(
        id: car.id,
        name: car.name,
        imageUrl: car.imageUrl,
        price: car.price,
        ticketsLeft: 0,
        totalTickets: car.totalTickets,
        year: car.year,
        specs: car.specs,
      );
      _cars[carIndex] = updatedCar;
    }

    notifyListeners();
  }
}
