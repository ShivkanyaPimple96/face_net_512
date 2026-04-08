// lib/widgets/match_result_widget.dart

import 'package:flutter/material.dart';
import '../models/face_record.dart';

class MatchResultWidget extends StatefulWidget {
  final ComparisonResult result;

  const MatchResultWidget({super.key, required this.result});

  @override
  State<MatchResultWidget> createState() => _MatchResultWidgetState();
}

class _MatchResultWidgetState extends State<MatchResultWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _anim = Tween<double>(
      begin: 0,
      end: widget.result.matchPercent / 100,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _verdictColor {
    switch (widget.result.verdict) {
      case MatchVerdict.samePerson:
        return const Color(0xFF2E7D32);
      case MatchVerdict.uncertain:
        return const Color(0xFFE65100);
      case MatchVerdict.differentPerson:
        return const Color(0xFFC62828);
    }
  }

  IconData get _verdictIcon {
    switch (widget.result.verdict) {
      case MatchVerdict.samePerson:
        return Icons.check_circle_outline;
      case MatchVerdict.uncertain:
        return Icons.help_outline;
      case MatchVerdict.differentPerson:
        return Icons.cancel_outlined;
    }
  }

  String get _verdictDescription {
    switch (widget.result.verdict) {
      case MatchVerdict.samePerson:
        return 'The two images appear to be the same person.';
      case MatchVerdict.uncertain:
        return 'Might be the same person. Manual review recommended.';
      case MatchVerdict.differentPerson:
        return 'The two images appear to be different people.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _verdictColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _verdictColor.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          // Animated circle
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: _anim.value,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(_verdictColor),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${(_anim.value * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: _verdictColor,
                        ),
                      ),
                      Text(
                        'match',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Verdict
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_verdictIcon, color: _verdictColor, size: 22),
              const SizedBox(width: 8),
              Text(
                widget.result.verdictLabel,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _verdictColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            _verdictDescription,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 14),

          // Stats row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat(
                  label: 'Similarity',
                  value: widget.result.rawSimilarity.toStringAsFixed(3),
                ),
                Container(width: 1, height: 30, color: Colors.grey.shade200),
                _Stat(label: 'Match %', value: widget.result.percentLabel),
                Container(width: 1, height: 30, color: Colors.grey.shade200),
                _Stat(
                  label: 'Result',
                  value: widget.result.verdict == MatchVerdict.samePerson
                      ? 'Match'
                      : widget.result.verdict == MatchVerdict.uncertain
                      ? 'Unsure'
                      : 'No match',
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Threshold legend — updated to match new thresholds
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: const [
              _ThresholdChip(
                color: Color(0xFF2E7D32),
                label: '>82.5% = same person',
              ),
              _ThresholdChip(
                color: Color(0xFFE65100),
                label: '72–82.5% = uncertain',
              ),
              _ThresholdChip(
                color: Color(0xFFC62828),
                label: '<72% = different',
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Accuracy tip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.tips_and_updates_outlined,
                  size: 14,
                  color: Colors.blue.shade600,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'For best accuracy: use a close portrait photo '
                    'where the face fills most of the frame.',
                    style: TextStyle(fontSize: 11, color: Colors.blue.shade700),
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

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
        ),
      ],
    );
  }
}

class _ThresholdChip extends StatelessWidget {
  final Color color;
  final String label;

  const _ThresholdChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// // lib/widgets/match_result_widget.dart

// import 'package:flutter/material.dart';
// import '../models/face_record.dart';

// class MatchResultWidget extends StatefulWidget {
//   final ComparisonResult result;

//   const MatchResultWidget({super.key, required this.result});

//   @override
//   State<MatchResultWidget> createState() => _MatchResultWidgetState();
// }

// class _MatchResultWidgetState extends State<MatchResultWidget>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _ctrl;
//   late Animation<double> _anim;

//   @override
//   void initState() {
//     super.initState();
//     _ctrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1000),
//     );
//     _anim = Tween<double>(
//       begin: 0,
//       end: widget.result.matchPercent / 100,
//     ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
//     _ctrl.forward();
//   }

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   Color get _verdictColor {
//     switch (widget.result.verdict) {
//       case MatchVerdict.samePerson:
//         return const Color(0xFF2E7D32);
//       case MatchVerdict.uncertain:
//         return const Color(0xFFE65100);
//       case MatchVerdict.differentPerson:
//         return const Color(0xFFC62828);
//     }
//   }

//   IconData get _verdictIcon {
//     switch (widget.result.verdict) {
//       case MatchVerdict.samePerson:
//         return Icons.check_circle_outline;
//       case MatchVerdict.uncertain:
//         return Icons.help_outline;
//       case MatchVerdict.differentPerson:
//         return Icons.cancel_outlined;
//     }
//   }

//   String get _verdictDescription {
//     switch (widget.result.verdict) {
//       case MatchVerdict.samePerson:
//         return 'The two images appear to be the same person.';
//       case MatchVerdict.uncertain:
//         return 'Might be the same person. Manual review recommended.';
//       case MatchVerdict.differentPerson:
//         return 'The two images appear to be different people.';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: _verdictColor.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: _verdictColor.withOpacity(0.25)),
//       ),
//       child: Column(
//         children: [
//           // Animated circular progress
//           AnimatedBuilder(
//             animation: _anim,
//             builder: (_, __) => SizedBox(
//               width: 130,
//               height: 130,
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   SizedBox.expand(
//                     child: CircularProgressIndicator(
//                       value: _anim.value,
//                       strokeWidth: 12,
//                       backgroundColor: Colors.grey.shade200,
//                       valueColor: AlwaysStoppedAnimation<Color>(_verdictColor),
//                     ),
//                   ),
//                   Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         '${(_anim.value * 100).toStringAsFixed(1)}%',
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           color: _verdictColor,
//                         ),
//                       ),
//                       Text(
//                         'match',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 16),

//           // Verdict row
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(_verdictIcon, color: _verdictColor, size: 22),
//               const SizedBox(width: 8),
//               Text(
//                 widget.result.verdictLabel,
//                 style: TextStyle(
//                   fontSize: 17,
//                   fontWeight: FontWeight.w700,
//                   color: _verdictColor,
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 8),

//           Text(
//             _verdictDescription,
//             textAlign: TextAlign.center,
//             style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
//           ),

//           const SizedBox(height: 14),

//           // Stats row
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: Colors.grey.shade200),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _Stat(
//                   label: 'Similarity',
//                   value: widget.result.rawSimilarity.toStringAsFixed(3),
//                 ),
//                 Container(width: 1, height: 30, color: Colors.grey.shade200),
//                 _Stat(label: 'Match %', value: widget.result.percentLabel),
//                 Container(width: 1, height: 30, color: Colors.grey.shade200),
//                 _Stat(
//                   label: 'Result',
//                   value: widget.result.verdict == MatchVerdict.samePerson
//                       ? 'Match'
//                       : widget.result.verdict == MatchVerdict.uncertain
//                       ? 'Unsure'
//                       : 'No match',
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 10),

//           // Threshold legend
//           Wrap(
//             spacing: 6,
//             runSpacing: 6,
//             alignment: WrapAlignment.center,
//             children: const [
//               _ThresholdChip(color: Color(0xFF2E7D32), label: '>87.5% = same'),
//               _ThresholdChip(
//                 color: Color(0xFFE65100),
//                 label: '80–87.5% = uncertain',
//               ),
//               _ThresholdChip(
//                 color: Color(0xFFC62828),
//                 label: '<80% = different',
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _Stat extends StatelessWidget {
//   final String label;
//   final String value;

//   const _Stat({required this.label, required this.value});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           label,
//           style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
//         ),
//       ],
//     );
//   }
// }

// class _ThresholdChip extends StatelessWidget {
//   final Color color;
//   final String label;

//   const _ThresholdChip({required this.color, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.10),
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(
//           fontSize: 10,
//           color: color,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }
// }
