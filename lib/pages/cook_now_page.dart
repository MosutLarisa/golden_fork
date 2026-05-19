import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/recipe_model.dart';
import '../common/app_theme.dart';

class CookNowPage extends StatefulWidget {
  final Recipe recipe;

  const CookNowPage({super.key, required this.recipe});

  @override
  State<CookNowPage> createState() => _CookNowPageState();
}

class _CookNowPageState extends State<CookNowPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Ținem ecranul aprins
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    // Permitem ecranului să se stingă după ce ieșim
    WakelockPlus.disable();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Pasul ${_currentIndex + 1} din ${widget.recipe.steps.length}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),

      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.recipe.steps.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          // Am extras conținutul într-un widget separat pentru a putea gestiona cronometrul fiecărui pas
          return _CookStepView(
            stepText: widget.recipe.steps[index],
            stepIndex: index,
          );
        },
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _currentIndex > 0
                  ? TextButton.icon(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon: const Icon(Icons.arrow_back_ios, size: 16),
                      label: const Text(
                        "Înapoi",
                        style: TextStyle(fontSize: 16),
                      ),
                      style: TextButton.styleFrom(foregroundColor: Colors.grey),
                    )
                  : const SizedBox(width: 100),

              ElevatedButton(
                onPressed: () {
                  if (_currentIndex < widget.recipe.steps.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "👨‍🍳 Felicitări! Ai terminat de gătit!",
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                  // ignore: deprecated_member_use
                  shadowColor: AppTheme.primary.withOpacity(0.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currentIndex < widget.recipe.steps.length - 1
                          ? "Următorul"
                          : "Am terminat!",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (_currentIndex < widget.recipe.steps.length - 1) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET-UL PENTRU FIECARE PAS (AICI ESTE MAGIA CRONOMETRULUI URIAȘ)
// ============================================================================

class _CookStepView extends StatefulWidget {
  final String stepText;
  final int stepIndex;

  const _CookStepView({required this.stepText, required this.stepIndex});

  @override
  State<_CookStepView> createState() => _CookStepViewState();
}

class _CookStepViewState extends State<_CookStepView> {
  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _extractTime();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Funcție "inteligentă" de citire a textului
  void _extractTime() {
    final RegExp timeRegex = RegExp(
      r'(\d+)\s*(minut|minute|min|m|oră|ore|h)\b',
      caseSensitive: false,
    );
    final match = timeRegex.firstMatch(widget.stepText);

    if (match != null) {
      int value = int.tryParse(match.group(1)!) ?? 0;
      String unit = match.group(2)!.toLowerCase();

      if (unit.startsWith('or') || unit == 'h') {
        _totalSeconds = value * 3600;
      } else {
        _totalSeconds = value * 60;
      }
      _remainingSeconds = _totalSeconds;
    }
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();
          setState(() => _isRunning = false);
          // Aici s-ar putea adăuga un sunet de alarmă în viitor!
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  String get _formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. Numărul Pasului
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              "${widget.stepIndex + 1}",
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 30),

          // 2. Textul Pasului (Extins pentru a ocupa spațiul de sus)
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                widget.stepText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),

          // 3. Cronometrul Uriaș (Apare doar dacă textul conține un timp)
          if (_totalSeconds > 0) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              decoration: BoxDecoration(
                color: _remainingSeconds == 0
                    // ignore: deprecated_member_use
                    ? Colors.green.withOpacity(0.2) // Se face verde când e gata
                    : (isDark ? Colors.grey[900] : Colors.white),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: _remainingSeconds == 0
                      ? Colors.green
                      // ignore: deprecated_member_use
                      : AppTheme.primary.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    _formattedTime,
                    style: TextStyle(
                      fontSize: 54, // Uriaș, să se vadă de la distanță!
                      fontWeight: FontWeight.bold,
                      color: _remainingSeconds == 0
                          ? Colors.green
                          : AppTheme.primary,
                      fontFeatures: const [
                        FontFeature.tabularFigures(),
                      ], // Ține numerele aliniate
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Buton Start / Pauză
                      ElevatedButton.icon(
                        onPressed: _remainingSeconds == 0 ? null : _toggleTimer,
                        icon: Icon(
                          _isRunning ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 28,
                        ),
                        label: Text(
                          _isRunning ? "PAUZĂ" : "START",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Buton Resetare (Vizibil doar dacă am pornit timerul sau s-a terminat)
                      if (_remainingSeconds != _totalSeconds)
                        IconButton(
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh, size: 30),
                          color: Colors.grey,
                          tooltip: "Resetează",
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
