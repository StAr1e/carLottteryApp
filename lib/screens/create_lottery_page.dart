import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart'; // <--- ADDED IMPORT
import '../models/car.dart';
import '../services/lottery_service.dart';

class CreateLotteryPage extends StatefulWidget {
  const CreateLotteryPage({super.key});

  @override
  State<CreateLotteryPage> createState() => _CreateLotteryPageState();
}

class _CreateLotteryPageState extends State<CreateLotteryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _imageController = TextEditingController();
  final _priceController = TextEditingController();
  // Renamed to 'totalTickets' for clarity in the UI
  final _totalTicketsController = TextEditingController(); 
  final _yearController = TextEditingController();
  final _specsController = TextEditingController();
  // Removed _ticketsController as it duplicates _totalTicketsController for a NEW car
  File? _selectedImage;

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    _priceController.dispose();
    _totalTicketsController.dispose();
    _yearController.dispose();
    _specsController.dispose();
    super.dispose();
  }

  // Helper method to create and show the snackbar
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // --- SUBMIT LOGIC FIX ---
  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      // 1. Get LotteryService instance using Provider
      final lotteryService =
          Provider.of<LotteryService>(context, listen: false);

      String finalImageUrl;
      if (_selectedImage != null) {
        // If image is picked from gallery, use its path
        finalImageUrl = _selectedImage!.path;
      } else if (_imageController.text.isNotEmpty) {
        // If image URL is entered, use the URL
        finalImageUrl = _imageController.text;
      } else {
        // Fallback default image
        finalImageUrl =
            'https://images.unsplash.com/photo-1503376763036-066120622c74?auto=format&fit=crop&w=800&q=80';
      }

      final totalTickets = int.parse(_totalTicketsController.text);
      final ticketPrice = int.parse(_priceController.text);
      
      // For a new lottery, ticketsLeft should equal totalTickets, and soldTickets should be 0.
      final car = Car(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        imageUrl: finalImageUrl,
        price: ticketPrice,
        ticketsLeft: totalTickets, // New lottery: remaining equals total
        totalTickets: totalTickets,
        // Assuming your Car model needs a soldTickets parameter, 
        // which would be 0 for a new draw.
        // If your Car model automatically calculates ticketsLeft from total and sold, 
        // you might pass soldTickets: 0 instead of ticketsLeft.
        // Based on the fields in the original code, I'll use ticketsLeft=totalTickets for now.
        year: _yearController.text,
        specs: _specsController.text,
      );

      // 2. Call the service method on the Provider instance
      lotteryService.addCar(car);

      Navigator.pop(context);
      _showSnackBar('Lottery created successfully!');

    } catch (e) {
      _showSnackBar('An error occurred while creating the lottery: $e');
    }
  }
  // ---------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'CREATE NEW DRAW',
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: Theme.of(context).primaryColor),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GestureDetector(
              onTap: _pickImageFromGallery,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFFD4AF37).withOpacity(0.3), width: 2),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                          return _buildImagePlaceholder();
                        }),
                      )
                    : _imageController.text.isNotEmpty &&
                            _imageController.text.startsWith('http')
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(_imageController.text,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                              return _buildImagePlaceholder();
                            }),
                          )
                        : _buildImagePlaceholder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickImageFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Car Name',
                hintText: 'e.g. Porsche 911 Turbo',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Image URL (Optional)',
                hintText: 'https://example.com/car.jpg',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: const Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Ticket Price (PKR)',
                hintText: 'e.g. 50000',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.currency_rupee),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || int.tryParse(v) == null ? 'Required and must be a number' : null,
            ),
            const SizedBox(height: 16),
            // Removed the redundant Tickets Remaining field
            TextFormField(
              controller: _totalTicketsController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Total Tickets (For the Draw)',
                hintText: 'e.g. 100',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.confirmation_number),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || int.tryParse(v) == null ? 'Required and must be a number' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _yearController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Year',
                hintText: 'e.g. 2023',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || int.tryParse(v) == null ? 'Required and must be a number' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _specsController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Specifications',
                hintText: 'e.g. V8 • 640 HP',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.info_outline),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _submitForm, // <-- CALLING THE CORRECT METHOD
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                ),
                child: const Text('LAUNCH LOTTERY',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
        const SizedBox(height: 12),
        Text('Tap to select car image',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
      ],
    );
  }
}