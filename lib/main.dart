import 'package:flutter/material.dart';

void main() {
  runApp(const GestureApp());
}

class GestureApp extends StatelessWidget {
  const GestureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Отслеживание жестов',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const GestureHomePage(),
    );
  }
}

class GestureHomePage extends StatefulWidget {
  const GestureHomePage({super.key});

  @override
  State<GestureHomePage> createState() => _GestureHomePageState();
}

class _GestureHomePageState extends State<GestureHomePage>
    with SingleTickerProviderStateMixin {
  String _lastGesture = "Сделайте жест";
  int _gestureCount = 0;
  final List<String> _gestureHistory = [];
  static const int _maxHistoryLength = 5;
  Color _backgroundColor = Colors.white;

  
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;


  double _scale = 1.0;
  double _previousScale = 1.0;
  Offset _previousFocalPoint = Offset.zero;


  bool _hasZoomedIn = false;
  bool _hasZoomedOut = false;
  String? _currentSwipeDirection;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _colorAnimation = ColorTween(begin: Colors.blue, end: Colors.red).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updateGesture(String gesture) {
    setState(() {
      _lastGesture = gesture;
      _gestureCount++;
      _gestureHistory.insert(0, "#${_gestureCount}: $gesture");
      if (_gestureHistory.length > _maxHistoryLength) {
        _gestureHistory.removeLast();
      }
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    });
  }

  void _handleTap() => _updateGesture("Тап");
  void _handleDoubleTap() => _updateGesture("Двойной тап");
  void _handleLongPress() => _updateGesture("Долгое нажатие");

  void _handleScaleStart(ScaleStartDetails details) {
    _previousScale = _scale;
    _previousFocalPoint = details.focalPoint;
    _hasZoomedIn = false;
    _hasZoomedOut = false;
    _currentSwipeDirection = null;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final Offset newFocalPoint = details.focalPoint;

    if (details.scale != 1.0) {
      _currentSwipeDirection = null;

      if (details.scale > 1.05 && !_hasZoomedIn) {
        _updateGesture("Увеличение");
        _hasZoomedIn = true;
        _hasZoomedOut = false;
      } else if (details.scale < 0.95 && !_hasZoomedOut) {
        _updateGesture("Уменьшение");
        _hasZoomedOut = true;
        _hasZoomedIn = false;
      }

      _scale = (_previousScale * details.scale).clamp(0.5, 2.0); 
    } else {
      final Offset delta = newFocalPoint - _previousFocalPoint;
      final double dx = delta.dx;
      final double dy = delta.dy;

      if (dx.abs() > 30 || dy.abs() > 30) {
        String? newDirection;
        if (dx.abs() > dy.abs()) {
          newDirection = dx > 0 ? "вправо" : "влево";
        } else {
          newDirection = dy > 0 ? "вниз" : "вверх";
        }

        if (newDirection != _currentSwipeDirection) {
          _updateGesture("Свайп $newDirection");
          _currentSwipeDirection = newDirection;
          _backgroundColor = _getSwipeColor(newDirection);
        }

        _previousFocalPoint = newFocalPoint;
      }
    }

    setState(() {});
  }

  Color _getSwipeColor(String direction) {
    switch (direction) {
      case 'вверх': return Colors.green.shade100;
      case 'вниз': return Colors.orange.shade100;
      case 'влево': return Colors.red.shade100;
      case 'вправо': return Colors.blue.shade100;
      default: return Colors.white;
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _previousScale = _scale.clamp(0.5, 2.0);
    _hasZoomedIn = false;
    _hasZoomedOut = false;
    _currentSwipeDirection = null;
  }

  void _zoomIn() {
    setState(() {
      _scale = (_scale * 1.2).clamp(0.5, 2.0);
      _previousScale = _scale;
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale / 1.2).clamp(0.5, 2.0);
      _previousScale = _scale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text("Отслеживание жестов"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "СЧЁТЧИК ЖЕСТОВ",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _gestureCount.toString(),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),

         
          Expanded(
            child: GestureDetector(
              onTap: _handleTap,
              onDoubleTap: _handleDoubleTap,
              onLongPress: _handleLongPress,
              onScaleStart: _handleScaleStart,
              onScaleUpdate: _handleScaleUpdate,
              onScaleEnd: _handleScaleEnd,
              child: Container(
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                ),
                child: ClipRRect( 
                  borderRadius: BorderRadius.circular(24),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          transform: Matrix4.identity()..scale(_scale),
                          transformAlignment: Alignment.center,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.phone_iphone_rounded,
                                  size: 80,
                                  color: _colorAnimation.value,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "ПОСЛЕДНИЙ ЖЕСТ:",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color.fromARGB(179, 92, 68, 68),
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  child: Text(
                                    _lastGesture,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Color.fromARGB(255, 77, 65, 65),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 25),
                                  child: Text(
                                    "Жесты:\nТап • Двойной тап • Долгое нажатие\nСвайп • Масштаб\nИли кнопки +/–",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color.fromARGB(179, 105, 83, 83),
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

         
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton.extended(
                  onPressed: _zoomOut,
                  label: const Text('–'),
                  backgroundColor: Colors.red.shade100,
                  foregroundColor: Colors.red,
                  icon: const Icon(Icons.remove, size: 20),
                ),
                FloatingActionButton.extended(
                  onPressed: _zoomIn,
                  label: const Text('+'),
                  backgroundColor: Colors.green.shade100,
                  foregroundColor: Colors.green,
                  icon: const Icon(Icons.add, size: 20),
                ),
              ],
            ),
          ),

         
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "История жестов:",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                if (_gestureHistory.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        "Жестов ещё не было",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: _gestureHistory.asMap().entries.map((entry) {
                      final gesture = entry.value;
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.blue.shade200,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          gesture,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}