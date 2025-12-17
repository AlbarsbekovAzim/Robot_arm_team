import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}

/// Цвета — использованы твои предпочтения: приглушённый бежевый, графитовый, оливковый.
const Color bgBeige = Color(0xFFF5F5F0);
const Color graphite = Color(0xFF2F4F4F);
const Color olive = Color(0xFF556B2F);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Joysticks Demo',
      theme: ThemeData(
        scaffoldBackgroundColor: bgBeige,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: olive),
      ),
      home: const JoystickPage(),
    );
  }
}

class JoystickPage extends StatefulWidget {
  const JoystickPage({super.key});
  @override
  State<JoystickPage> createState() => _JoystickPageState();
}

class _JoystickPageState extends State<JoystickPage> {
  Offset leftValue = Offset.zero;   // normalized (-1..1)
  Offset rightValue = Offset.zero;  // normalized (-1..1)
  bool enabled = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final joystickSize = math.min(size.width, size.height) * 0.34;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Joysticks'),
        backgroundColor: graphite,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            // Display current values for debugging / UI feedback
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _valueBox('Left', leftValue),
                  _powerButton(),
                  _valueBox('Right', rightValue),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Joysticks row
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Joystick(
                    size: joystickSize,
                    onChanged: enabled ? (v) {
                      setState(() => leftValue = v);
                      // TODO: send to device
                    } : (_) {},
                    label: 'L',
                  ),
                  Joystick(
                    size: joystickSize,
                    onChanged: enabled ? (v) {
                      setState(() => rightValue = v);
                      // TODO: send to device
                    } : (_) {},
                    label: 'R',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _valueBox(String title, Offset v) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: graphite.withOpacity(0.12), blurRadius: 6)],
          ),
          child: Text('x:${v.dx.toStringAsFixed(2)}\ny:${v.dy.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'monospace')),
        ),
      ],
    );
  }

  Widget _powerButton() {
    return Column(
      children: [
        const Text('Turn on/off', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () {
            setState(() => enabled = !enabled);
            // TODO: handle actual enable/disable logic here
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 84,
            height: 46,
            decoration: BoxDecoration(
              color: enabled ? olive : Colors.white,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: graphite.withOpacity(0.15)),
              boxShadow: [
                BoxShadow(color: graphite.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 3))
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: enabled ? 44 : 6,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: enabled ? Colors.white : graphite,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Center(
                  child: Text(enabled ? 'Turn on' : 'Turn off',
                      style: TextStyle(color: enabled ? Colors.white : Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Simple on-screen joystick widget.
/// Calls [onChanged] with normalized Offset where dx/dy in [-1..1].
class Joystick extends StatefulWidget {
  final ValueChanged<Offset> onChanged;
  final double size;
  final String? label;

  const Joystick({
    super.key,
    required this.onChanged,
    required this.size,
    this.label,
  });

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  Offset _knob = Offset.zero; // local offset in pixels relative to center
  late double radius;
  late double knobRadius;

  @override
  void initState() {
    super.initState();
    radius = widget.size / 2;
    knobRadius = widget.size * 0.18;
  }

  void _updateFromLocal(Offset local) {
    // local is in widget coords, origin at top-left. Convert to center-based coords.
    final center = Offset(widget.size / 2, widget.size / 2);
    Offset delta = local - center;

    // constrain to circle
    if (delta.distance > radius - knobRadius) {
      delta = Offset.fromDirection(delta.direction, radius - knobRadius);
    }

    setState(() => _knob = delta);

    // normalized (-1..1)
    final normalized = Offset((delta.dx / (radius - knobRadius)).clamp(-1.0, 1.0),
        (delta.dy / (radius - knobRadius)).clamp(-1.0, 1.0));
    // In many control systems, up is negative y; keep raw value (positive down) or invert if needed.
    widget.onChanged(normalized);
  }

  void _reset() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: GestureDetector(
        onPanStart: (details) => _updateFromLocal(details.localPosition),
        onPanUpdate: (details) => _updateFromLocal(details.localPosition),
        onPanEnd: (_) => _reset(),
        onTapUp: (_) => _reset(),
        child: Stack(
          children: [
            // outer circle
            Center(
              child: Container(
                width: radius * 2,
                height: radius * 2,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: graphite.withOpacity(0.08), blurRadius: 8)],
                ),
              ),
            ),
            // grid / crosshair
            Center(
              child: SizedBox(
                width: radius * 1.7,
                height: radius * 1.7,
                child: CustomPaint(painter: _GridPainter()),
              ),
            ),
            // label top-left
            if (widget.label != null)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: graphite, borderRadius: BorderRadius.circular(6)),
                  child: Text(widget.label!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            // knob
            Center(
              child: Transform.translate(
                offset: _knob,
                child: Container(
                  width: knobRadius * 2,
                  height: knobRadius * 2,
                  decoration: BoxDecoration(
                    color: olive,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: graphite.withOpacity(0.18), blurRadius: 6, offset: const Offset(0, 3))],
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = graphite.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width / 2, size.height / 2);
    // cross lines
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), paint);
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), paint);

    // concentric circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, (size.width / 2) * (i / 3), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
