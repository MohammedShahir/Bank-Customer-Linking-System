import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor = Color(0xFF74B3B5);
  static const Color secondaryColor = Color(0xFF7A94BA);
}

// class AppTitle {
//   // النص فقط
//   static const String appTitleText = 'بنك واحد';

//   // ويدجت جاهز مع الستايل
//   static Text styledTitle() {
//     return const Text(
//       appTitleText,
//       style: TextStyle(
//         fontSize: 24,
//         fontWeight: FontWeight.bold,
//         fontFamily: 'Harmattan',
//       ),
//     );
//   }
// }

class AppTitle {
  static const String appTitleText = 'بنك واحد';

  static Widget styledTitleWithBack(VoidCallback? onBack) {
    return Row(
      children: [
        IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
        const SizedBox(width: 8),
        const Text(
          appTitleText,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Harmattan',
          ),
        ),
      ],
    );
  }

  static Widget styledTitle() {
    return const Text(
      appTitleText,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        fontFamily: 'Harmattan',
      ),
    );
  }
}
