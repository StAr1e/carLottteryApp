import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/car.dart';
import '../services/lottery_service.dart'; // Import service to call buyTicket
import 'car_image_hover_zoom.dart';

class CarCard extends StatefulWidget {
  final Car car;
  
  const CarCard({
    super.key,
    required this.car,
  });

  @override
  State<CarCard> createState() => _CarCardState();
}

class _CarCardState extends State<CarCard> {
  // State to manage the quantity of tickets the user wants to buy
  int _quantity = 1;

  // Helper for soft gold color
  final Color _softGold = const Color(0xFFE5B951);

  // --- Purchase Dialog and Logic ---

  void _showBuyTicketDialog(BuildContext context, LotteryService service) {
    // Reset quantity every time the dialog is opened
    _quantity = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        // Use a StatefulWidget inside the modal to manage the quantity state
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final double totalPrice = widget.car.price * _quantity.toDouble();

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buy Tickets for ${widget.car.name}',
                      style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  // Ticket Price
                  Text('Price per ticket: \$${widget.car.price}',
                      style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7))),
                  const SizedBox(height: 24),

                  // Quantity Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Quantity:', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600)),
                      
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            color: _softGold,
                            onPressed: _quantity > 1
                                ? () => setModalState(() => _quantity--)
                                : null,
                          ),
                          Text('$_quantity', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            color: _softGold,
                            onPressed: _quantity < widget.car.ticketsLeft
                                ? () => setModalState(() => _quantity++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Divider(height: 32),
                  
                  // Total Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Cost:', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('\$${totalPrice.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: _softGold)),
                    ],
                  ),
                  
                  const SizedBox(height: 24),

                  // Confirmation Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Call the service method
                        service.buyTicket(widget.car, _quantity);

                        // Close the dialog and show success message
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Successfully purchased $_quantity tickets for ${widget.car.name}!'),
                            backgroundColor: _softGold,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        // Force CarCard to update its own state (tickets left)
                        setState(() {}); 
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _softGold,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('CONFIRM PURCHASE', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Widget Build Method ---

  @override
  Widget build(BuildContext context) {
    // Get the service instance from the context
    final service = Provider.of<LotteryService>(context, listen: false);

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final cardSurfaceColor = isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
    final onSurfaceColor = isDarkMode ? Colors.white : Colors.black87;
    
    // Calculate remaining tickets ratio for progress bar
    final double progress = widget.car.ticketsLeft / widget.car.totalTickets;
    final int ticketsSold = widget.car.totalTickets - widget.car.ticketsLeft;
    final bool isSoldOut = widget.car.ticketsLeft <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardSurfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image with Hover Zoom
          CarImageHoverZoom(
            imageUrl: widget.car.imageUrl,
            height: 200,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Car Name
                Text(
                  widget.car.name,
                  style: GoogleFonts.poppins(
                    color: _softGold,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                
                // Specs & Year
                Row(
                  children: [
                    Icon(Icons.directions_car_filled_outlined, size: 16, color: onSurfaceColor.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Text('${widget.car.year} • ${widget.car.specs}',
                        style: TextStyle(color: onSurfaceColor.withOpacity(0.7))),
                    const Spacer(),
                    Text('\$${widget.car.price} / Ticket',
                        style: GoogleFonts.lato(
                            color: onSurfaceColor, fontWeight: FontWeight.bold)),
                  ],
                ),
                
                const SizedBox(height: 20),

                // Progress Bar
                LinearProgressIndicator(
                  value: 1.0 - progress,
                  backgroundColor: onSurfaceColor.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(isSoldOut ? Colors.red : _softGold),
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 10,
                ),
                
                const SizedBox(height: 8),
                
                // Ticket Counts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${ticketsSold} SOLD',
                      style: GoogleFonts.lato(
                        color: _softGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 12
                      ),
                    ),
                    Text(
                      isSoldOut ? 'SOLD OUT' : '${widget.car.ticketsLeft} TICKETS LEFT',
                      style: GoogleFonts.lato(
                        color: isSoldOut ? Colors.red : onSurfaceColor.withOpacity(0.7),
                        fontWeight: FontWeight.w500,
                        fontSize: 12
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSoldOut
                        ? null // Disable button if sold out
                        : () => _showBuyTicketDialog(context, service),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSoldOut ? Colors.grey : _softGold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isSoldOut ? 'SOLD OUT' : 'BUY TICKETS',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}