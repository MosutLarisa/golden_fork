// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';

class RecipeStepTimer extends StatefulWidget {
  final String stepText;
  final int stepIndex;

  const RecipeStepTimer({
    super.key,
    required this.stepText,
    required this.stepIndex,
  });

  @override
  State<RecipeStepTimer> createState() => _RecipeStepTimerState();
}

class _RecipeStepTimerState extends State<RecipeStepTimer> {
  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isRunning = false;
  bool _hasTimer = false;

  @override
  void initState() {
    super.initState();
    _extractTimeFromText();
  }

  // Funcția "inteligentă" care citește textul și caută minutele
  void _extractTimeFromText() {
    // Expresie regulată: caută orice număr urmat de "min" sau "minute"
    final RegExp regExp = RegExp(r'(\d+)\s*(min|minute)', caseSensitive: false);
    final match = regExp.firstMatch(widget.stepText);

    if (match != null && match.group(1) != null) {
      final minutes = int.tryParse(match.group(1)!);
      if (minutes != null && minutes > 0) {
        _totalSeconds = minutes * 60;
        _remainingSeconds = _totalSeconds;
        _hasTimer = true;
      }
    }
  }

  void _toggleTimer() {
    if (_isRunning) {
      // Punem pe pauză
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      // Pornim sau reluăm cronometrul
      if (_remainingSeconds == 0) _remainingSeconds = _totalSeconds;

      setState(() => _isRunning = true);

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();
          setState(() => _isRunning = false);
          _showTimerFinishedDialog();
        }
      });
    }
  }

  void _showTimerFinishedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.timerFinishedTitle),
        content: Text(
          '${AppStrings.stepWord} ${widget.stepIndex + 1} ${AppStrings.timerFinishedDesc}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              AppStrings.okBtn,
              style: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer
        ?.cancel(); // Oprim cronometrul dacă ieșim din pagină ca să nu consume memorie
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bulina cu numărul pasului
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              "${widget.stepIndex + 1}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),

          // Textul pasului + Butonul de Cronometru (dacă există)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    widget.stepText,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.textDark,
                      height: 1.5,
                    ),
                  ),
                ),
                if (_hasTimer) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _toggleTimer,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isRunning
                            ? AppTheme.secondary.withOpacity(0.15)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _isRunning
                              ? AppTheme.secondary
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isRunning
                                ? Icons.pause_circle_outline
                                : Icons.timer_outlined,
                            color: _isRunning
                                ? AppTheme.secondary
                                : AppTheme.textDark,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isRunning
                                ? _formatTime(_remainingSeconds)
                                : '${AppStrings.startTimer} (${_totalSeconds ~/ 60} min)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isRunning
                                  ? AppTheme.secondary
                                  : AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
