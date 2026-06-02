import 'package:dummy_app/theme/app_theme_2.dart';
import 'package:dummy_app/widgets/widgets.dart';
import 'package:flutter/material.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  My Profile Screen (inner)
// ══════════════════════════════════════════════════════════════════════════════
class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});
  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: AppColors.of(context).bg2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.of(context).text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: AppColors.of(context).green),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Avatar section
          Container(
            color: AppColors.of(context).bg2,
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                Stack(
                  children: [
                     WAAvatar(
                      emoji: '🦸‍♂️',
                      size: 100,
                      showRing: true,
                      ringColor: AppColors.of(context).green,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.of(context).green,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Vincent Vega',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.of(context).text,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.of(context).green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'online',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.of(context).green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Editable fields
          _editableField(context, 'About', 'Hey there! I am using WhatsApp 🍔'),
          const SizedBox(height: 8),
          _editableField(context, 'Phone', '+1 323 555 0182', editable: false),
          const SizedBox(height: 8),

          // ── Media strip
          Container(
            color: AppColors.of(context).bg2,
            child: Column(
              children: [
                const SectionLabel('MEDIA, LINKS AND DOCS'),
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: ['🏙️', '⚡', '🚗']
                        .map(
                          (e) => Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: AppColors.of(context).bg3,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(e, style: TextStyle(fontSize: 36)),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _editableField(
    BuildContext context,
    String label,
    String value, {
    bool editable = true,
  }) {
    return Container(
      color: AppColors.of(context).bg2,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.of(context).green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.of(context).text,
                  ),
                ),
              ],
            ),
          ),
          if (editable)
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: AppColors.of(context).text3,
                size: 20,
              ),
              onPressed: () => _editSheet(context, label, value),
            ),
        ],
      ),
    );
  }

  void _editSheet(BuildContext context, String field, String current) {
    final ctrl = TextEditingController(text: current);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.of(context).bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit $field',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.of(context).text,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: TextStyle(color: AppColors.of(context).text, fontSize: 16),
              decoration: InputDecoration(
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.of(context).green),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.of(context).green,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.of(context).text2),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.of(context).green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Save'),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
