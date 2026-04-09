import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/skymap_provider.dart';
import '../models/space_body.dart';
import '../painters/skymap_painter.dart';

class SkyMapViewScreen extends StatefulWidget {
  @override
  _SkyMapViewScreenState createState() => _SkyMapViewScreenState();
}

class _SkyMapViewScreenState extends State<SkyMapViewScreen> {
  SkyMapPainter? _painter;
  bool _showInfo = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SkyMapProvider>(context, listen: false).startRenderLoop();
    });
  }

  void _processTap(TapDownDetails details) {
    if (_painter != null) {
      SpaceBody? tappedBody = _painter!.checkBodyAtPoint(details.localPosition);
      if (tappedBody != null) {
        _openBodyInfo(tappedBody);
      }
    }
  }

  void _openBodyInfo(SpaceBody body) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1a1a2e), Color(0xFF0f0f1a)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _bodyAccentColor(body.type).withOpacity(0.4),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _bodyAccentColor(body.type).withOpacity(0.15),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _bodyAccentColor(body.type).withOpacity(0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _bodyAccentColor(body.type).withOpacity(0.15),
                        border: Border.all(
                          color: _bodyAccentColor(body.type).withOpacity(0.4),
                        ),
                      ),
                      child: Icon(
                        _bodyIcon(body.type),
                        color: _bodyAccentColor(body.type),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            body.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _bodyTypeLabel(body.type),
                            style: TextStyle(
                              fontSize: 12,
                              color: _bodyAccentColor(body.type).withOpacity(0.8),
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white38, size: 20),
                    ),
                  ],
                ),
              ),

              // Stats row
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    _statChip(
                      Icons.brightness_3,
                      'Magnitude',
                      body.magnitude.toStringAsFixed(1),
                      _bodyAccentColor(body.type),
                    ),
                    const SizedBox(width: 10),
                    _statChip(
                      Icons.category_outlined,
                      'Type',
                      _bodyTypeLabel(body.type),
                      Colors.white38,
                    ),
                  ],
                ),
              ),

              // Description
              if (body.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      body.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: color.withOpacity(0.7)),
                const SizedBox(width: 5),
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        color: color.withOpacity(0.7),
                        letterSpacing: 0.8)),
              ],
            ),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }

  IconData _bodyIcon(BodyCategory type) {
    switch (type) {
      case BodyCategory.sun:        return Icons.wb_sunny_rounded;
      case BodyCategory.moon:       return Icons.nightlight_round;
      case BodyCategory.planet:     return Icons.public;
      case BodyCategory.star:       return Icons.star_rounded;
      case BodyCategory.constellation: return Icons.stars_rounded;
    }
  }

  Color _bodyAccentColor(BodyCategory type) {
    switch (type) {
      case BodyCategory.sun:        return const Color(0xFFFFD700);
      case BodyCategory.moon:       return const Color(0xFFAADDFF);
      case BodyCategory.planet:     return const Color(0xFFFF9955);
      case BodyCategory.star:       return const Color(0xFFBBDDFF);
      case BodyCategory.constellation: return const Color(0xFF6699FF);
    }
  }

  String _bodyTypeLabel(BodyCategory type) {
    switch (type) {
      case BodyCategory.sun:        return 'STAR  •  OUR SUN';
      case BodyCategory.moon:       return 'NATURAL SATELLITE';
      case BodyCategory.planet:     return 'PLANET';
      case BodyCategory.star:       return 'STAR';
      case BodyCategory.constellation: return 'CONSTELLATION';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SkyMapProvider>(
      builder: (context, provider, child) {
        _painter = SkyMapPainter(viewableBodies: provider.viewableBodies);

        return Scaffold(
          body: GestureDetector(
            onTapDown: _processTap,
            onLongPress: () => setState(() => _showInfo = !_showInfo),
            child: Stack(
              children: [
                // Sky canvas
                CustomPaint(
                  painter: _painter,
                  size: Size.infinite,
                ),

                // Top-right HUD
                if (_showInfo)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 12,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0a0a1a).withOpacity(0.75),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.remove_red_eye_outlined,
                              color: Colors.white54, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            '${provider.viewableBodies.length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 14),
                          Icon(Icons.memory, color: Colors.white54, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            '${provider.frameRate} fps',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Bottom hint
                if (_showInfo)
                  Positioned(
                    bottom: MediaQuery.of(context).padding.bottom + 24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0a0a1a).withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: const Text(
                          'Tap objects for details  •  Hold to hide',
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
