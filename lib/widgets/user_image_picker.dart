// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';

// class UserImagePicker extends StatefulWidget {
//   const UserImagePicker({
//     super.key,
//     required this.onPickedImage,
//   });

//   final void Function(File pickedImage) onPickedImage;

//   @override
//   State<UserImagePicker> createState() => _UserImagePickerState();
// }

// class _UserImagePickerState extends State<UserImagePicker> {
//   @override
//   Widget build(BuildContext context) {
//     File? pickedImageFile;

//     void imagePicker() async {
//       final pickedImage = await ImagePicker.pickImage(
//         source: ImageSource.camera,
//         maxWidth: 150,
//         imageQuality: 50,
//       );

//       if (pickedImage == null) {
//         return;
//       }

//       setState(() {
//         pickedImageFile = File(pickedImage.path);
//       });
//     }

//     return Column(
//       children: [
//         CircleAvatar(
//             radius: 50,
//             backgroundColor: Colors.grey,
//             foregroundImage:
//                 pickedImageFile != null ? FileImage(pickedImageFile!) : null),
//         TextButton.icon(
//           label: const Text('Upload Image'),
//           onPressed: imagePicker,
//           icon: const Icon(Icons.image),
//         ),
//       ],
//     );
//   }
// }
