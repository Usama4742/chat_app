// import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
// import 'package:flutter/material.dart';

// class ChatEmojiPicker extends StatelessWidget {
//   const ChatEmojiPicker({
//     super.key,
//     required this.controller,
//   });

//   final TextEditingController controller;

//   @override
//   Widget build(BuildContext context) {
//     return EmojiPicker(
//       textEditingController: controller,
//       onEmojiSelected: (category, emoji) {},
//       onBackspacePressed: () {
//         if (controller.text.isEmpty) return;

//         final selection = controller.selection;

//         if (!selection.isValid || selection.start <= 0) {
//           controller.text =
//               controller.text.substring(0, controller.text.length - 1);

//           controller.selection = TextSelection.collapsed(
//             offset: controller.text.length,
//           );

//           return;
//         }

//         final text = controller.text;

//         final newText = text.replaceRange(
//           selection.start - 1,
//           selection.start,
//           '',
//         );

//         controller.value = TextEditingValue(
//           text: newText,
//           selection: TextSelection.collapsed(
//             offset: selection.start - 1,
//           ),
//         );
//       },
//       config: const Config(
//         height: 300,
//         checkPlatformCompatibility: true,
//         emojiViewConfig: EmojiViewConfig(
//           columns: 7,
//           emojiSizeMax: 28,
//         ),
//         categoryViewConfig: CategoryViewConfig(),
//         bottomActionBarConfig: BottomActionBarConfig(),
//         searchViewConfig: SearchViewConfig(),
//       ),
//     );
//   }
// }