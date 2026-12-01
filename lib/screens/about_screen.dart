// import 'package:flutter/material.dart';

// class AboutScreen extends StatefulWidget {
//   const AboutScreen({super.key});
//   @override
//   State<AboutScreen> createState() => _AboutScreenState();
// }

// class _AboutScreenState extends State<AboutScreen> {
//   String _nickname = 'Guest Student';
//   String _bio = 'Kuliyyah of ICT · Year 2 · Loves nasi ayam and clean code.';
//   String _matric = '202300000';

//   final _nicknameCtrl = TextEditingController();
//   final _bioCtrl = TextEditingController();
//   final _matricCtrl = TextEditingController();
//   bool _editing = false;
//   @override
//   void initState() {
//     super.initState();
//     _nicknameCtrl.text = _nickname; // pre-fill from current state
//     _bioCtrl.text = _bio;
//     _matricCtrl.text = _matric;
//   }

//   @override
//   void dispose() {
//     _nicknameCtrl.dispose();
//     _bioCtrl.dispose();
//     _matricCtrl.dispose();
//     super.dispose();
//   }

//   void _toggleEdit() {
//     setState(() {
//       if (_editing) {
//         // leaving edit mode: copy controller values into state
//         final nickname = _nicknameCtrl.text.trim();
//         _nickname = nickname.isEmpty ? 'Guest Student' : nickname;

//         _bio = _bioCtrl.text.trim();
//         _matric = _matricCtrl.text.trim();

//         _nicknameCtrl.text = _nickname;
//         _bioCtrl.text = _bio;
//         _matricCtrl.text = _matric;
//       }

//       _editing = !_editing;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('My Profile'),
//         actions: [
//           IconButton(
//             icon: Icon(_editing ? Icons.check : Icons.edit),
//             onPressed: _toggleEdit,
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const CircleAvatar(
//               radius: 48,
//               backgroundImage: AssetImage(
//                 'assets/me.jpg',
//               ),
//             ),
//             const SizedBox(height: 12),
//             if (_editing) ...[
//               TextField(
//                 controller: _nicknameCtrl,
//                 decoration: const InputDecoration(
//                   labelText: 'Nickname',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.person),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               TextField(
//                 controller: _bioCtrl,
//                 maxLines: 3,
//                 keyboardType: TextInputType.multiline,
//                 decoration: const InputDecoration(
//                   labelText: 'Bio',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               TextField(
//                 controller: _matricCtrl,
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(
//                   labelText: 'Matric Number',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.badge),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               ElevatedButton.icon(
//                 onPressed: _toggleEdit,
//                 icon: const Icon(Icons.save),
//                 label: const Text('Save'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   setState(() {
//                     _nickname = 'Guest Student';
//                     _bio = 'Kuliyyah of ICT · Year 2 · Loves nasi ayam and clean code.';
//                     _matric = '202300000';

//                     _nicknameCtrl.text = _nickname;
//                     _bioCtrl.text = _bio;
//                     _matricCtrl.text = _matric;
//                   });
//                 },
//                 child: const Text('Reset'),
//               ),
//             ] else ...[
//               Text(
//                 _nickname,
//                 style: Theme.of(context).textTheme.headlineSmall,
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 _bio,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.black54),
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 'Matric No: $_matric',
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: Colors.grey, fontSize: 12),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:findback/widgets/status_badge.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Application information
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Logo placeholder
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.search,
                        size: 40,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'FindBack',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'A campus notice board for lost glasses, '
                      'keys and student IDs. Every report moves '
                      'from Lost to Found to Returned.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Reuse existing status badge widget
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        StatusBadge(status: 'Lost'),
                        StatusBadge(status: 'Found'),
                        StatusBadge(status: 'Returned'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Team information
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Team',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),

                    const SizedBox(height: 12),

                    const _TeamMember(
                      initial: 'HR',
                      name: 'Hannan Rozlan',
                      matric: '2319717',
                      role: 'Developer',
                    ),

                    const Divider(),

                    const _TeamMember(
                      initial: 'HF',
                      name: 'Haikal Faiq',
                      matric: '2318463',
                      role: 'Developer',
                    ),

                    const Divider(),

                    const _TeamMember(
                      initial: 'HS',
                      name: 'Harith Syafi',
                      matric: '2313387',
                      role: 'Developer',
                    ),

                    const Divider(),

                    const _TeamMember(
                      initial: 'MA',
                      name: 'Mirza Aqashah',
                      matric: '2319639',
                      role: 'Developer',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Course information
            Text(
              'CSCI 4311 – Mobile Application Development',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              'Section 1\n'
              'Department of Computer Science\n'
              'Kulliyyah of Information and Communication Technology\n'
              'International Islamic University Malaysia',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Version 1.0 · Built with Flutter',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// Reusable team member widget
class _TeamMember extends StatelessWidget {
  final String initial;
  final String name;
  final String matric;
  final String role;

  const _TeamMember({
    required this.initial,
    required this.name,
    required this.matric,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Text(
              initial,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  matric,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  role,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
