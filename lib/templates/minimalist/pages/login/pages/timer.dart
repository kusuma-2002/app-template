// import 'dart:async';

// import 'package:flutter/material.dart';

// import '../../../../../constants/color_constants.dart';

// class ResendCodeTimer extends StatefulWidget {
//   @override
//   _ResendCodeTimerState createState() => _ResendCodeTimerState();
// }

// class _ResendCodeTimerState extends State<ResendCodeTimer> {
//   int _remainingSeconds = 60;
//   late Timer _timer;

//   @override
//   void initState() {
//     super.initState();
//     startTimer();
//   }

//   void startTimer() {
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       setState(() {
//         if (_remainingSeconds > 0) {
//           _remainingSeconds--;
//         } else {
//           _timer.cancel();
//         }
//       });
//     });
//   }

//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.topRight,
//       child: Text(
//         _remainingSeconds > 0
//             ? "Resend code after $_remainingSeconds seconds"
//             : "Resend code",
//         style: TextStyle(
//             color: _remainingSeconds > 0
//                 ? Colors.black
//                 : ColorConstants.primaryColor),
//       ),
//     );
//   }
// }
