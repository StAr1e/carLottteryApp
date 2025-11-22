import 'package:flutter/material.dart';
import 'dart:io'; // Needed for File class

class CarImageHoverZoom extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;
  final double zoomScale;
  final BorderRadius borderRadius;

  const CarImageHoverZoom({
    super.key,
    required this.imageUrl,
    this.width = double.infinity,
    this.height = 200,
    this.zoomScale = 1.05,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  State<CarImageHoverZoom> createState() => _CarImageHoverZoomState();
}

class _CarImageHoverZoomState extends State<CarImageHoverZoom> {
  bool _isHovering = false;

  // Function to determine which Image widget to use
  Widget _buildImageWidget() {
    // Check if the path looks like a local file path (not starting with 'http')
    final isLocalFile = !widget.imageUrl.startsWith('http');
    final file = isLocalFile ? File(widget.imageUrl) : null;
    
    // Default image if neither a local file nor a network URL is available
    Widget defaultImage = Container(
      color: Colors.grey[300],
      child: const Center(child: Icon(Icons.directions_car, size: 50, color: Colors.grey)),
    );

    if (isLocalFile && file != null) {
      // 1. Use Image.file for local paths
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => defaultImage,
      );
    } else if (widget.imageUrl.isNotEmpty) {
      // 2. Use Image.network for web URLs
      return Image.network(
        widget.imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(child: CircularProgressIndicator(value: loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null));
        },
        errorBuilder: (context, error, stackTrace) => defaultImage,
      );
    } else {
      return defaultImage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          width: widget.width,
          height: widget.height,
          
          transform: Matrix4.identity()..scale(_isHovering ? widget.zoomScale : 1.0),
          transformAlignment: Alignment.center,
          
          // Use the dynamic image builder here
          child: _buildImageWidget(),
        ),
      ),
    );
  }
}